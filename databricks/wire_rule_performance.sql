-- Wire rule effectiveness, customer friction, and alert-fatigue audit (Databricks SQL)
-- Case Study 07: Outbound Wire Fraud Analysis
--
-- Aggregates transaction_reviews and fraud_claims to one row per transaction_id before joining.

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
        SUM(fraud_loss) AS total_fraud_exposure,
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
        COALESCE(c.total_fraud_exposure, 0) AS total_fraud_exposure,
        COALESCE(c.net_realized_loss, 0) AS net_realized_loss
    FROM transactions t
    LEFT JOIN rule_metadata rm
        ON t.rule_id = rm.rule_id
    LEFT JOIN review_one_row r
        ON t.transaction_id = r.transaction_id
    LEFT JOIN claims_by_transaction c
        ON t.transaction_id = c.transaction_id
    WHERE UPPER(t.product_type) = 'WIRE'
)
SELECT
    rule_id,
    rule_name,
    COUNT(*) AS evaluated_wires,
    SUM(is_fraud) AS confirmed_fraud_wires,
    SUM(CASE WHEN decision IN ('DECLINED', 'REVIEW') THEN is_fraud ELSE 0 END) AS fraud_detected,
    SUM(CASE WHEN decision IN ('DECLINED', 'REVIEW') THEN is_legitimate ELSE 0 END) AS legitimate_blocked_or_referred,
    SUM(CASE WHEN decision = 'APPROVED' THEN 1 ELSE 0 END) AS approved_wires,
    ROUND(
        100.0 * SUM(CASE WHEN decision IN ('DECLINED', 'REVIEW') THEN is_fraud ELSE 0 END)
        / NULLIF(SUM(is_fraud), 0),
        2
    ) AS fraud_capture_rate_pct,
    ROUND(
        100.0 * SUM(CASE WHEN decision IN ('DECLINED', 'REVIEW') AND is_fraud = 1 THEN total_fraud_exposure ELSE 0 END)
        / NULLIF(SUM(CASE WHEN is_fraud = 1 THEN total_fraud_exposure ELSE 0 END), 0),
        2
    ) AS dollar_capture_rate_pct,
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
