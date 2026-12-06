-- Exercise 7.3: Wire Rule Effectiveness, Friction & Alert-Fatigue Audit (Databricks SQL)
-- Case Study 07: Q4 Outbound Wire Loss Surge
--
-- Always aggregate transaction_reviews and fraud_claims to 1 row per transaction_id first.
--
-- Self-check checkpoints:
--   - W101: 5 evaluated, 1 confirmed fraud, 100.00% capture, 60.00% approval, 50.00% legit blocked/referred share (25.00% conv FPR)
--   - W202: 7 evaluated, 3 confirmed fraud, 33.33% count capture, 71.43% approval, 50.00% legit blocked/referred share
--   - W303: 8 evaluated, 2 confirmed fraud,  0.00% count capture, 62.50% approval, 100.00% legit blocked/referred share (50.00% conv FPR)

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
    rule_name
    -- TODO: Compute evaluated_wires, confirmed_fraud_wires, fraud_detected,
    --       legitimate_blocked_or_referred, approved_wires,
    --       fraud_capture_rate_pct, dollar_capture_rate_pct, approval_rate_pct,
    --       legitimate_share_of_blocked_or_referred_pct, conventional_fpr_pct, net_realized_loss
FROM population
GROUP BY rule_id, rule_name
ORDER BY rule_id;
