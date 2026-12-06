-- Exercise 8.3: Scam Warning Friction, Burst Velocity & Rule Performance (Databricks SQL)
-- Case Study 08: Q4 Zelle Bank-Impersonator Scam Wave
--
-- Self-check checkpoints:
--   - Part A (warnings + active call): 6 tx had both warning & active call -> 5 PROCEEDED_ANYWAY (100% fraud), 1 CANCELLED (TXZ020)
--   - Part B (rapid repeat bursts <= 15 min): 2 bursts -> C019 (TXZ004 -> TXZ005, 11 min) & C021 (TXZ013 -> TXZ014, 6 min post-ATO)
--   - Part C (rule KPIs): Z101 100% capture / 0% legit share | Z202 25% capture / 66.67% legit share | Z303 0% capture / 100% legit share (57.14% FPR)

-- ============================================================================
-- PART A: Scam Warning & Active Call Effectiveness Matrix (fill in the TODOs)
-- ============================================================================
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
    z.is_me_to_me_claim
    -- TODO: Add tx_count, confirmed_fraud_count, fraud_rate_pct, net_realized_loss
FROM transactions t
JOIN zelle_details z
    ON t.transaction_id = z.transaction_id
LEFT JOIN claims_by_transaction c
    ON t.transaction_id = c.transaction_id
WHERE UPPER(t.product_type) = 'ZELLE'
GROUP BY z.scam_warning_shown, z.scam_warning_action, z.active_call_detected, z.is_me_to_me_claim
ORDER BY z.scam_warning_shown DESC, z.active_call_detected DESC, z.scam_warning_action;

-- ============================================================================
-- PART B: Rapid Burst Velocity & Pre-Zelle ATO Detection (fill in the TODOs)
-- ============================================================================
-- TODO: Use LAG(transaction_date) OVER (PARTITION BY customer_id ORDER BY transaction_date)
--       with TIMESTAMPDIFF(MINUTE, prev_tx_time, transaction_date) <= 15
--       to detect split-amount / rapid-burst Zelle cash-outs.
-- TODO: Also join customer_events (PASSWORD_RESET -> MFA_METHOD_CHANGED -> ZELLE within 30 min)
--       to surface C021's ATO sequence (TXZ013, TXZ014).

-- ============================================================================
-- PART C: Zelle Rule KPI Comparison (Z101, Z202, Z303) (fill in the TODOs)
-- ============================================================================
-- TODO: Join transactions (product_type = 'ZELLE'), rule_metadata, deduplicated
--       transaction_reviews, and deduplicated fraud_claims to compute capture rate,
--       approval rate, legitimate share of blocked/referred, and conventional FPR.
