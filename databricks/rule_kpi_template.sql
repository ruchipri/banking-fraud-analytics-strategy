-- Rule KPI template.
-- Assumptions: TRANSACTIONS contains DECISION and RULE_ID;
-- TRANSACTION_REVIEWS contains one final outcome per transaction.
-- If reviews can contain multiple rows, deduplicate them first.

WITH review_one_row AS (
    SELECT
        transaction_id,
        MAX(CASE WHEN UPPER(final_outcome) = 'FRAUD' THEN 1 ELSE 0 END) AS is_fraud,
        MAX(CASE WHEN UPPER(final_outcome) = 'LEGITIMATE' THEN 1 ELSE 0 END) AS is_legitimate
    FROM transaction_reviews
    GROUP BY transaction_id
),
population AS (
    SELECT
        t.transaction_id,
        t.rule_id,
        UPPER(t.decision) AS decision,
        COALESCE(r.is_fraud, 0) AS is_fraud,
        COALESCE(r.is_legitimate, 0) AS is_legitimate
    FROM transactions t
    LEFT JOIN review_one_row r
        ON t.transaction_id = r.transaction_id
    WHERE UPPER(t.product_type) = 'ACH'
)
SELECT
    rule_id,
    COUNT(*) AS evaluated_transactions,
    SUM(is_fraud) AS confirmed_fraud_transactions,
    SUM(CASE WHEN decision IN ('DECLINED', 'REVIEW') THEN is_fraud ELSE 0 END) AS fraud_detected,
    SUM(CASE WHEN decision IN ('DECLINED', 'REVIEW') THEN is_legitimate ELSE 0 END) AS legitimate_blocked_or_referred,
    SUM(CASE WHEN decision = 'APPROVED' THEN 1 ELSE 0 END) AS approved_transactions,
    100.0 * SUM(CASE WHEN decision IN ('DECLINED', 'REVIEW') THEN is_fraud ELSE 0 END)
        / NULLIF(SUM(is_fraud), 0) AS fraud_capture_rate_pct,
    100.0 * SUM(CASE WHEN decision = 'APPROVED' THEN 1 ELSE 0 END)
        / NULLIF(COUNT(*), 0) AS approval_rate_pct,
    100.0 * SUM(CASE WHEN decision IN ('DECLINED', 'REVIEW') THEN is_legitimate ELSE 0 END)
        / NULLIF(SUM(CASE WHEN decision IN ('DECLINED', 'REVIEW') THEN 1 ELSE 0 END), 0)
        AS legitimate_share_of_blocked_or_referred_pct
FROM population
GROUP BY rule_id
ORDER BY rule_id;
