-- Exercise 7.1: Wire Portfolio Exposure, Gross vs. Net Loss & Recall Recovery (Databricks SQL)
-- Case Study 07: Q4 Outbound Wire Loss Surge
--
-- Grain warning:
--   TXW009 has TWO rows in fraud_claims ($50,000 + $35,000; recoveries $15,000 + $10,000).
--   Aggregate fraud_claims to 1 row per transaction_id BEFORE joining to transactions/wire_details.
--
-- Semantics:
--   - Prevented exposure:   liability_party = 'PREVENTED' (tx was DECLINED or HELD_CANCELLED before settlement)
--   - Gross realized loss:  liability_party <> 'PREVENTED'
--   - Net realized loss:    gross_realized_loss - recovered_amount
--   - Reporting lag (days): DATEDIFF(claim_date, CAST(transaction_date AS DATE))
--
-- Self-check checkpoints (all 20 wires in Q4 2026):
--   - Total wires = 20 ($698,500 volume), Confirmed fraud = 6 ($294,000 exposure)
--   - Prevented = 2 wires ($91,500) | Gross realized = 4 wires ($202,500)
--   - Recovered = $37,000 | Net realized loss = $165,500 (18.27% recovery, 4.17d avg lag)
--   - DOMESTIC: 13 wires ($407,500), $86,500 net | INTERNATIONAL: 7 wires ($291,000), $79,000 net

WITH claims_by_transaction AS (
    -- TODO: Aggregate fraud_claims to 1 row per transaction_id.
    -- Separate prevented_amount vs. gross_realized_loss vs. recovered_amount,
    -- and capture MAX(claim_date) for reporting lag.
    SELECT
        transaction_id,
        MAX(CASE WHEN confirmed_fraud THEN 1 ELSE 0 END) AS confirmed_fraud,
        SUM(CASE WHEN liability_party = 'PREVENTED' THEN fraud_loss ELSE 0 END) AS prevented_amount,
        SUM(CASE WHEN liability_party <> 'PREVENTED' THEN fraud_loss ELSE 0 END) AS gross_realized_loss,
        SUM(COALESCE(recovery_amount, 0)) AS recovered_amount,
        MAX(claim_date) AS claim_date
    FROM fraud_claims
    GROUP BY transaction_id
),
wire_population AS (
    -- TODO: Join transactions (product_type = 'WIRE') with wire_details, customers, and claims_by_transaction.
    SELECT
        t.transaction_id,
        t.amount,
        w.wire_scope,
        cu.customer_type,
        cu.age_band,
        COALESCE(c.confirmed_fraud, 0) AS confirmed_fraud,
        COALESCE(c.prevented_amount, 0) AS prevented_amount,
        COALESCE(c.gross_realized_loss, 0) AS gross_realized_loss,
        COALESCE(c.recovered_amount, 0) AS recovered_amount,
        CASE
            WHEN c.claim_date IS NOT NULL
                THEN DATEDIFF(c.claim_date, CAST(t.transaction_date AS DATE))
            ELSE NULL
        END AS reporting_lag_days
    FROM transactions t
    JOIN wire_details w
        ON t.transaction_id = w.transaction_id
    JOIN customers cu
        ON t.customer_id = cu.customer_id
    LEFT JOIN claims_by_transaction c
        ON t.transaction_id = c.transaction_id
    WHERE UPPER(t.product_type) = 'WIRE'
)
-- TODO: Write your final aggregation grouped by wire_scope (and try a second query by customer_type / age_band).
-- Expected columns:
--   wire_scope, total_wires, total_volume, confirmed_fraud_wires,
--   prevented_amount, gross_realized_loss, recovered_amount, net_realized_loss,
--   net_recovery_rate_pct, avg_reporting_lag_days
SELECT
    wire_scope
    -- TODO: Add metric expressions here
FROM wire_population
GROUP BY wire_scope
ORDER BY wire_scope;
