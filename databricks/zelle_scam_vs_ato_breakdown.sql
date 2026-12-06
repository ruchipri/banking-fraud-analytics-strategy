-- Exercise 8.1: Zelle Claim Typology, Reg E vs. Impersonation Liability & Net Loss (Databricks SQL)
-- Case Study 08: Q4 Zelle Bank-Impersonator Scam Wave
--
-- Self-check checkpoints (all 24 Zelle transactions in Q4 2026):
--   - Total Zelle volume: 24 transactions ($17,315); Confirmed fraud: 8 transactions ($10,550 exposure)
--   - Prevented (TXZ014, TXZ016): 2 transactions ($2,950 prevented)
--   - Gross realized: 6 transactions ($7,600 gross, $400 recovered, $7,200 net realized loss)
--   - Bank-borne net realized loss: $6,100 (84.72% of net realized loss)

WITH claims_by_transaction AS (
    SELECT
        transaction_id,
        MAX(claim_type) AS claim_type,
        MAX(liability_party) AS liability_party,
        SUM(CASE WHEN liability_party = 'PREVENTED' THEN fraud_loss ELSE 0 END) AS prevented_amount,
        SUM(CASE WHEN liability_party <> 'PREVENTED' THEN fraud_loss ELSE 0 END) AS gross_realized_loss,
        SUM(COALESCE(recovery_amount, 0)) AS recovered_amount
    FROM fraud_claims
    GROUP BY transaction_id
),
zelle_claims AS (
    SELECT
        t.transaction_id,
        t.amount,
        t.decision,
        z.is_me_to_me_claim,
        c.claim_type,
        c.liability_party,
        c.prevented_amount,
        c.gross_realized_loss,
        c.recovered_amount,
        c.gross_realized_loss - c.recovered_amount AS net_realized_loss
    FROM transactions t
    JOIN zelle_details z
        ON t.transaction_id = z.transaction_id
    JOIN claims_by_transaction c
        ON t.transaction_id = c.transaction_id
    WHERE UPPER(t.product_type) = 'ZELLE'
)
SELECT
    claim_type,
    liability_party
    -- TODO: Add claim_tx_count, prevented_amount, gross_realized_loss,
    --       recovered_amount, net_realized_loss, avg_tx_amount,
    --       and share_of_net_loss_pct using SUM(...) OVER ()
FROM zelle_claims
GROUP BY claim_type, liability_party
ORDER BY claim_type, liability_party; -- Switch to ORDER BY net_realized_loss DESC once added
