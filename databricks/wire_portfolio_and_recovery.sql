-- Wire portfolio exposure, gross vs. net realized loss, and recall recovery (Databricks SQL)
-- Case Study 07: Outbound Wire Fraud Analysis
--
-- Grain warning:
--   TXW009 has two rows in fraud_claims ($50,000 + $35,000; recoveries $15,000 + $10,000).
--   Claims are aggregated to one row per transaction_id before joining to transactions/wire_details.
--
-- Loss definitions:
--   - prevented_amount:    confirmed fraud blocked/held before settlement (liability_party = 'PREVENTED')
--   - gross_realized_loss: settled confirmed fraud before recall recovery (liability_party <> 'PREVENTED')
--   - net_realized_loss:   gross_realized_loss - recovered_amount

-- 1. Portfolio exposure and recall recovery by wire scope (DOMESTIC vs. INTERNATIONAL)
WITH claims_by_transaction AS (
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
    SELECT
        t.transaction_id,
        t.amount,
        w.wire_scope,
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
    LEFT JOIN claims_by_transaction c
        ON t.transaction_id = c.transaction_id
    WHERE UPPER(t.product_type) = 'WIRE'
)
SELECT
    wire_scope,
    COUNT(*) AS total_wires,
    SUM(amount) AS total_volume,
    SUM(confirmed_fraud) AS confirmed_fraud_wires,
    SUM(CASE WHEN prevented_amount > 0 THEN 1 ELSE 0 END) AS prevented_wires,
    SUM(prevented_amount) AS prevented_amount,
    SUM(CASE WHEN gross_realized_loss > 0 THEN 1 ELSE 0 END) AS realized_fraud_wires,
    SUM(gross_realized_loss) AS gross_realized_loss,
    SUM(recovered_amount) AS recovered_amount,
    SUM(gross_realized_loss - recovered_amount) AS net_realized_loss,
    ROUND(
        100.0 * SUM(recovered_amount) / NULLIF(SUM(gross_realized_loss), 0),
        2
    ) AS net_recovery_rate_pct,
    ROUND(AVG(reporting_lag_days), 2) AS avg_reporting_lag_days
FROM wire_population
GROUP BY wire_scope
ORDER BY wire_scope;

-- 2. Customer segment exposure and baseline monthly volume multiple
WITH claims_by_transaction AS (
    SELECT
        transaction_id,
        MAX(CASE WHEN confirmed_fraud THEN 1 ELSE 0 END) AS confirmed_fraud,
        SUM(CASE WHEN liability_party = 'PREVENTED' THEN fraud_loss ELSE 0 END) AS prevented_amount,
        SUM(CASE WHEN liability_party <> 'PREVENTED' THEN fraud_loss ELSE 0 END) AS gross_realized_loss,
        SUM(COALESCE(recovery_amount, 0)) AS recovered_amount
    FROM fraud_claims
    GROUP BY transaction_id
),
wire_segments AS (
    SELECT
        t.transaction_id,
        t.amount,
        cu.customer_type,
        cu.age_band,
        cu.avg_monthly_outbound_amount,
        COALESCE(c.confirmed_fraud, 0) AS confirmed_fraud,
        COALESCE(c.prevented_amount, 0) AS prevented_amount,
        COALESCE(c.gross_realized_loss, 0) AS gross_realized_loss,
        COALESCE(c.recovered_amount, 0) AS recovered_amount
    FROM transactions t
    JOIN wire_details w
        ON t.transaction_id = w.transaction_id
    JOIN customers cu
        ON t.customer_id = cu.customer_id
    LEFT JOIN claims_by_transaction c
        ON t.transaction_id = c.transaction_id
    WHERE UPPER(t.product_type) = 'WIRE'
)
SELECT
    customer_type,
    age_band,
    COUNT(*) AS total_wires,
    SUM(confirmed_fraud) AS confirmed_fraud_wires,
    SUM(prevented_amount) AS prevented_amount,
    SUM(gross_realized_loss) AS gross_realized_loss,
    SUM(gross_realized_loss - recovered_amount) AS net_realized_loss,
    ROUND(AVG(amount / NULLIF(avg_monthly_outbound_amount, 0)), 2) AS avg_tx_to_monthly_baseline_ratio
FROM wire_segments
GROUP BY customer_type, age_band
ORDER BY net_realized_loss DESC, customer_type, age_band;
