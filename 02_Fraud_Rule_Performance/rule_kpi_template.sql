-- Rule KPI template.
-- Assumptions: TRANSACTIONS contains DECISION and RULE_ID;
-- TRANSACTION_REVIEWS contains one final outcome per transaction.
-- If reviews can contain multiple rows, deduplicate them first.

WITH review_one_row AS (
    SELECT
        transaction_id,
        MAX(IFF(UPPER(final_outcome) = 'FRAUD', 1, 0)) AS is_fraud,
        MAX(IFF(UPPER(final_outcome) = 'LEGITIMATE', 1, 0)) AS is_legitimate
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
    SUM(IFF(decision IN ('DECLINED', 'REVIEW'), is_fraud, 0)) AS fraud_detected,
    SUM(IFF(decision IN ('DECLINED', 'REVIEW'), is_legitimate, 0)) AS legitimate_blocked_or_referred,
    SUM(IFF(decision = 'APPROVED', 1, 0)) AS approved_transactions,
    100.0 * SUM(IFF(decision IN ('DECLINED', 'REVIEW'), is_fraud, 0))
        / NULLIF(SUM(is_fraud), 0) AS fraud_capture_rate_pct,
    100.0 * SUM(IFF(decision = 'APPROVED', 1, 0))
        / NULLIF(COUNT(*), 0) AS approval_rate_pct,
    100.0 * SUM(IFF(decision IN ('DECLINED', 'REVIEW'), is_legitimate, 0))
        / NULLIF(SUM(IFF(decision IN ('DECLINED', 'REVIEW'), 1, 0)), 0)
        AS legitimate_share_of_blocked_or_referred_pct
FROM population
GROUP BY rule_id
ORDER BY rule_id;
