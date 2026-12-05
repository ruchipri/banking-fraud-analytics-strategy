-- Daily ACH portfolio metrics (Databricks SQL)
-- Assumed tables: TRANSACTIONS and FRAUD_CLAIMS.
-- Claims are aggregated first to prevent one-to-many join fan-out.

WITH claims_by_transaction AS (
    SELECT
        transaction_id,
        MAX(CASE WHEN confirmed_fraud = TRUE THEN 1 ELSE 0 END) AS confirmed_fraud,
        SUM(CASE WHEN confirmed_fraud = TRUE THEN fraud_loss ELSE 0 END) AS confirmed_fraud_loss
    FROM fraud_claims
    GROUP BY transaction_id
),
daily_ach AS (
    SELECT
        CAST(t.transaction_date AS DATE) AS transaction_day,
        COUNT(*) AS ach_transaction_count,
        SUM(t.amount) AS ach_transaction_amount,
        SUM(COALESCE(c.confirmed_fraud, 0)) AS confirmed_fraud_count,
        SUM(COALESCE(c.confirmed_fraud_loss, 0)) AS confirmed_fraud_loss
    FROM transactions t
    LEFT JOIN claims_by_transaction c
        ON t.transaction_id = c.transaction_id
    WHERE UPPER(t.product_type) = 'ACH'
      AND t.transaction_date >= TIMESTAMP '2026-11-01 00:00:00'
      AND t.transaction_date <  TIMESTAMP '2026-12-01 00:00:00'
    GROUP BY CAST(t.transaction_date AS DATE)
)
SELECT
    transaction_day,
    ach_transaction_count,
    ach_transaction_amount,
    confirmed_fraud_count,
    confirmed_fraud_loss,
    100.0 * confirmed_fraud_count
        / NULLIF(ach_transaction_count, 0) AS fraud_rate_pct
FROM daily_ach
ORDER BY transaction_day;
