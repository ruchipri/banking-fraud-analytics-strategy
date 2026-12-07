-- Zelle claim typology, Reg E vs. impersonation liability, and net loss (Databricks SQL)
-- Case Study 08: Zelle Impersonator Scam & Mule Network Analysis
--
-- Aggregates fraud_claims to one row per transaction_id before joining to transactions/zelle_details.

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
        CASE WHEN z.is_me_to_me_claim THEN 1 ELSE 0 END AS is_me_to_me,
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
    liability_party,
    COUNT(*) AS claim_tx_count,
    SUM(is_me_to_me) AS me_to_me_tx_count,
    SUM(prevented_amount) AS prevented_amount,
    SUM(gross_realized_loss) AS gross_realized_loss,
    SUM(recovered_amount) AS recovered_amount,
    SUM(net_realized_loss) AS net_realized_loss,
    ROUND(AVG(amount), 2) AS avg_tx_amount,
    ROUND(
        100.0 * SUM(net_realized_loss) / NULLIF(SUM(SUM(net_realized_loss)) OVER (), 0),
        2
    ) AS share_of_net_loss_pct
FROM zelle_claims
GROUP BY claim_type, liability_party
ORDER BY net_realized_loss DESC, claim_type;
