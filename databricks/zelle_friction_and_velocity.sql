-- Zelle scam warning friction effectiveness, burst velocity, ATO sequence, and rule KPIs (Databricks SQL)
-- Case Study 08: Zelle Impersonator Scam & Mule Network Analysis

-- 1. Scam warning & active-call coaching effectiveness matrix
WITH claims_by_transaction AS (
    SELECT
        transaction_id,
        MAX(CASE WHEN confirmed_fraud THEN 1 ELSE 0 END) AS confirmed_fraud,
        SUM(CASE WHEN liability_party <> 'PREVENTED' THEN fraud_loss - COALESCE(recovery_amount, 0) ELSE 0 END) AS net_realized_loss
    FROM fraud_claims
    GROUP BY transaction_id
)
SELECT
    z.scam_warning_shown,
    z.scam_warning_action,
    z.active_call_detected,
    z.is_me_to_me_claim,
    COUNT(*) AS tx_count,
    SUM(COALESCE(c.confirmed_fraud, 0)) AS confirmed_fraud_count,
    ROUND(
        100.0 * SUM(COALESCE(c.confirmed_fraud, 0)) / NULLIF(COUNT(*), 0),
        2
    ) AS fraud_rate_pct,
    SUM(COALESCE(c.net_realized_loss, 0)) AS net_realized_loss
FROM transactions t
JOIN zelle_details z
    ON t.transaction_id = z.transaction_id
LEFT JOIN claims_by_transaction c
    ON t.transaction_id = c.transaction_id
WHERE UPPER(t.product_type) = 'ZELLE'
GROUP BY
    z.scam_warning_shown,
    z.scam_warning_action,
    z.active_call_detected,
    z.is_me_to_me_claim
ORDER BY z.scam_warning_shown DESC, z.active_call_detected DESC, z.scam_warning_action;

-- 2. Rapid burst repeat-send velocity detection (<= 15 minutes apart)
WITH zelle_sequence AS (
    SELECT
        t.customer_id,
        t.transaction_id,
        t.amount,
        t.decision,
        t.transaction_date,
        z.recipient_token,
        LAG(t.transaction_id) OVER (PARTITION BY t.customer_id ORDER BY t.transaction_date) AS prev_tx_id,
        LAG(t.transaction_date) OVER (PARTITION BY t.customer_id ORDER BY t.transaction_date) AS prev_tx_time
    FROM transactions t
    JOIN zelle_details z
        ON t.transaction_id = z.transaction_id
    WHERE UPPER(t.product_type) = 'ZELLE'
)
SELECT
    customer_id,
    prev_tx_id,
    transaction_id,
    recipient_token,
    amount,
    decision,
    TIMESTAMPDIFF(MINUTE, prev_tx_time, transaction_date) AS mins_between_sends
FROM zelle_sequence
WHERE prev_tx_time IS NOT NULL
  AND TIMESTAMPDIFF(MINUTE, prev_tx_time, transaction_date) <= 15
ORDER BY customer_id, transaction_date;

-- 3. Pre-Zelle ATO sequence (PASSWORD_RESET -> MFA_METHOD_CHANGED -> ZELLE within 30 minutes)
WITH pwd_resets AS (
    SELECT
        customer_id,
        event_timestamp AS reset_time,
        device_fingerprint
    FROM customer_events
    WHERE UPPER(event_type) = 'PASSWORD_RESET'
),
mfa_changes AS (
    SELECT
        customer_id,
        event_timestamp AS mfa_change_time,
        device_fingerprint
    FROM customer_events
    WHERE UPPER(event_type) = 'MFA_METHOD_CHANGED'
)
SELECT
    t.customer_id,
    p.reset_time,
    m.mfa_change_time,
    t.transaction_id,
    t.amount,
    t.decision,
    t.transaction_date,
    z.recipient_token,
    TIMESTAMPDIFF(MINUTE, p.reset_time, t.transaction_date) AS mins_since_pwd_reset
FROM pwd_resets p
JOIN mfa_changes m
    ON p.customer_id = m.customer_id
   AND m.mfa_change_time >= p.reset_time
   AND m.mfa_change_time < DATEADD(MINUTE, 30, p.reset_time)
JOIN transactions t
    ON t.customer_id = m.customer_id
   AND t.transaction_date >= m.mfa_change_time
   AND t.transaction_date < DATEADD(MINUTE, 30, m.mfa_change_time)
   AND UPPER(t.product_type) = 'ZELLE'
JOIN zelle_details z
    ON t.transaction_id = z.transaction_id
ORDER BY t.customer_id, t.transaction_date;

-- 4. Zelle rule KPI comparison (Z101, Z202, Z303)
WITH review_one_row AS (
    SELECT
        transaction_id,
        MAX(CASE WHEN UPPER(final_outcome) = 'FRAUD' THEN 1 ELSE 0 END) AS is_fraud,
        MAX(CASE WHEN UPPER(final_outcome) = 'LEGITIMATE' THEN 1 ELSE 0 END) AS is_legitimate
    FROM transaction_reviews
    GROUP BY transaction_id
),
claims_by_transaction AS (
    SELECT
        transaction_id,
        SUM(CASE WHEN liability_party <> 'PREVENTED' THEN fraud_loss - COALESCE(recovery_amount, 0) ELSE 0 END) AS net_realized_loss
    FROM fraud_claims
    GROUP BY transaction_id
),
population AS (
    SELECT
        t.transaction_id,
        t.rule_id,
        rm.rule_name,
        UPPER(t.decision) AS decision,
        COALESCE(r.is_fraud, 0) AS is_fraud,
        COALESCE(r.is_legitimate, 0) AS is_legitimate,
        COALESCE(c.net_realized_loss, 0) AS net_realized_loss
    FROM transactions t
    LEFT JOIN rule_metadata rm
        ON t.rule_id = rm.rule_id
    LEFT JOIN review_one_row r
        ON t.transaction_id = r.transaction_id
    LEFT JOIN claims_by_transaction c
        ON t.transaction_id = c.transaction_id
    WHERE UPPER(t.product_type) = 'ZELLE'
)
SELECT
    rule_id,
    rule_name,
    COUNT(*) AS evaluated_tx,
    SUM(is_fraud) AS confirmed_fraud_tx,
    SUM(CASE WHEN decision IN ('DECLINED', 'REVIEW') THEN is_fraud ELSE 0 END) AS fraud_detected,
    SUM(CASE WHEN decision IN ('DECLINED', 'REVIEW') THEN is_legitimate ELSE 0 END) AS legitimate_blocked_or_referred,
    SUM(CASE WHEN decision = 'APPROVED' THEN 1 ELSE 0 END) AS approved_tx,
    ROUND(
        100.0 * SUM(CASE WHEN decision IN ('DECLINED', 'REVIEW') THEN is_fraud ELSE 0 END)
        / NULLIF(SUM(is_fraud), 0),
        2
    ) AS fraud_capture_rate_pct,
    ROUND(
        100.0 * SUM(CASE WHEN decision = 'APPROVED' THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0),
        2
    ) AS approval_rate_pct,
    ROUND(
        100.0 * SUM(CASE WHEN decision IN ('DECLINED', 'REVIEW') THEN is_legitimate ELSE 0 END)
        / NULLIF(SUM(CASE WHEN decision IN ('DECLINED', 'REVIEW') THEN 1 ELSE 0 END), 0),
        2
    ) AS legitimate_share_of_blocked_or_referred_pct,
    ROUND(
        100.0 * SUM(CASE WHEN decision IN ('DECLINED', 'REVIEW') THEN is_legitimate ELSE 0 END)
        / NULLIF(SUM(is_legitimate), 0),
        2
    ) AS conventional_fpr_pct,
    SUM(net_realized_loss) AS net_realized_loss
FROM population
GROUP BY rule_id, rule_name
ORDER BY rule_id;
