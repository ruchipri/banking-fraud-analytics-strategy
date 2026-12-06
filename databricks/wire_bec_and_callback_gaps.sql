-- Exercise 7.2: BEC Redirects, Callback Verification Gaps & Pre-Wire ATO Signals (Databricks SQL)
-- Case Study 07: Q4 Outbound Wire Loss Surge
--
-- Part A: Risk matrix by (beneficiary_instructions_changed_flag, callback_outcome)
--   Checkpoints:
--     - beneficiary_instructions_changed_flag = TRUE -> 5 wires, 4 confirmed fraud, $154,500 gross / $117,500 net (+ $62,000 prevented)
--     - CUSTOMER_INSISTED_OVERRIDE -> 1 wire (TXW009), $85,000 gross / $60,000 net
--
-- Part B: Pre-wire ATO sequence detection (within 60 minutes before wire)
--   Checkpoint:
--     - Should surface TXW015 (customer C017, $31,000 INTL_WIRE to MX, 38 min after NEW_DEVICE login)

-- ============================================================================
-- PART A: Callback & Instruction-Change Risk Matrix (fill in the TODOs)
-- ============================================================================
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
    w.callback_outcome
    -- TODO: Add total_wires, confirmed_fraud_wires, prevented_amount,
    --       gross_realized_loss, recovered_amount, net_realized_loss, and fraud_rate_pct
FROM transactions t
JOIN wire_details w
    ON t.transaction_id = w.transaction_id
LEFT JOIN claims_by_transaction c
    ON t.transaction_id = c.transaction_id
WHERE UPPER(t.product_type) = 'WIRE'
GROUP BY w.beneficiary_instructions_changed_flag, w.callback_outcome
ORDER BY w.beneficiary_instructions_changed_flag DESC, w.callback_outcome;

-- ============================================================================
-- PART B: Pre-Wire Account Takeover (ATO) Event Sequence (fill in the TODOs)
-- ============================================================================
-- TODO: Join customer_events (e.g., LOGIN with risk_flag = 'NEW_DEVICE' followed by
--       PHONE_NUMBER_CHANGED, WIRE_LIMIT_INCREASE, or ADD_WIRE_BENEFICIARY)
--       to outbound WIRE transactions within 60 minutes, plus payee_registry
--       for watchlist status.
-- Hint: Use TIMESTAMPDIFF(MINUTE, start_time, t.transaction_date) or DATEADD(MINUTE, 60, ...).
