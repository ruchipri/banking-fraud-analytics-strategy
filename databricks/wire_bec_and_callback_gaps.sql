-- BEC redirects, callback verification gaps, and pre-wire ATO detection (Databricks SQL)
-- Case Study 07: Outbound Wire Fraud Analysis
--
-- Claims are aggregated to transaction grain before joining to prevent fan-out on TXW009.

-- 1. Callback verification & changed-instructions risk matrix
WITH claims_by_transaction AS (
    SELECT
        transaction_id,
        MAX(CASE WHEN confirmed_fraud THEN 1 ELSE 0 END) AS confirmed_fraud,
        SUM(CASE WHEN liability_party = 'PREVENTED' THEN fraud_loss ELSE 0 END) AS prevented_amount,
        SUM(CASE WHEN liability_party <> 'PREVENTED' THEN fraud_loss ELSE 0 END) AS gross_realized_loss,
        SUM(COALESCE(recovery_amount, 0)) AS recovered_amount
    FROM fraud_claims
    GROUP BY transaction_id
)
SELECT
    w.beneficiary_instructions_changed_flag,
    w.callback_outcome,
    COUNT(*) AS total_wires,
    SUM(COALESCE(c.confirmed_fraud, 0)) AS confirmed_fraud_wires,
    ROUND(
        100.0 * SUM(COALESCE(c.confirmed_fraud, 0)) / NULLIF(COUNT(*), 0),
        2
    ) AS fraud_rate_pct,
    SUM(COALESCE(c.prevented_amount, 0)) AS prevented_amount,
    SUM(COALESCE(c.gross_realized_loss, 0)) AS gross_realized_loss,
    SUM(COALESCE(c.recovered_amount, 0)) AS recovered_amount,
    SUM(COALESCE(c.gross_realized_loss, 0) - COALESCE(c.recovered_amount, 0)) AS net_realized_loss
FROM transactions t
JOIN wire_details w
    ON t.transaction_id = w.transaction_id
LEFT JOIN claims_by_transaction c
    ON t.transaction_id = c.transaction_id
WHERE UPPER(t.product_type) = 'WIRE'
GROUP BY w.beneficiary_instructions_changed_flag, w.callback_outcome
ORDER BY w.beneficiary_instructions_changed_flag DESC, net_realized_loss DESC, w.callback_outcome;

-- 2. Pre-wire Account Takeover (ATO) event-sequence detection within 60 minutes
WITH new_device_logins AS (
    SELECT
        customer_id,
        event_timestamp AS login_time,
        device_fingerprint AS login_device,
        ip_address AS login_ip
    FROM customer_events
    WHERE UPPER(event_type) = 'LOGIN'
      AND UPPER(risk_flag) = 'NEW_DEVICE'
),
high_risk_changes AS (
    SELECT
        customer_id,
        event_type,
        event_timestamp AS change_time
    FROM customer_events
    WHERE UPPER(event_type) IN ('PHONE_NUMBER_CHANGED', 'WIRE_LIMIT_INCREASE', 'ADD_WIRE_BENEFICIARY')
)
SELECT
    t.transaction_id,
    t.customer_id,
    t.amount,
    w.beneficiary_country,
    l.login_time,
    MIN(ch.change_time) AS first_high_risk_change,
    COUNT(DISTINCT ch.event_type) AS high_risk_events_count,
    t.transaction_date,
    TIMESTAMPDIFF(MINUTE, l.login_time, t.transaction_date) AS mins_since_new_device_login,
    COALESCE(pr.is_known_mule_or_watchlist, FALSE) AS is_known_mule_or_watchlist
FROM new_device_logins l
JOIN high_risk_changes ch
    ON l.customer_id = ch.customer_id
   AND ch.change_time >= l.login_time
   AND ch.change_time < DATEADD(MINUTE, 60, l.login_time)
JOIN transactions t
    ON t.customer_id = l.customer_id
   AND t.transaction_date >= ch.change_time
   AND t.transaction_date < DATEADD(MINUTE, 60, l.login_time)
   AND UPPER(t.product_type) = 'WIRE'
JOIN wire_details w
    ON t.transaction_id = w.transaction_id
LEFT JOIN payee_registry pr
    ON t.destination_account = pr.recipient_id
   AND UPPER(pr.rail) = 'WIRE'
GROUP BY
    t.transaction_id,
    t.customer_id,
    t.amount,
    w.beneficiary_country,
    l.login_time,
    t.transaction_date,
    pr.is_known_mule_or_watchlist
ORDER BY t.transaction_date;
