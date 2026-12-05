-- Monthly confirmed ACH fraud loss and prior-month comparison.
WITH claims_by_transaction AS (
    SELECT
        transaction_id,
        MAX(IFF(confirmed_fraud = TRUE, 1, 0)) AS confirmed_fraud,
        SUM(IFF(confirmed_fraud = TRUE, fraud_loss, 0)) AS fraud_loss
    FROM fraud_claims
    GROUP BY transaction_id
),
monthly AS (
    SELECT
        DATE_TRUNC('MONTH', t.transaction_date)::DATE AS month_start,
        SUM(COALESCE(c.fraud_loss, 0)) AS monthly_fraud_loss,
        SUM(COALESCE(c.confirmed_fraud, 0)) AS confirmed_fraud_count
    FROM transactions t
    LEFT JOIN claims_by_transaction c
      ON t.transaction_id = c.transaction_id
    WHERE UPPER(t.product_type) = 'ACH'
    GROUP BY 1
),
trend AS (
    SELECT
        month_start,
        monthly_fraud_loss,
        confirmed_fraud_count,
        LAG(monthly_fraud_loss) OVER (ORDER BY month_start) AS prior_month_loss,
        AVG(monthly_fraud_loss) OVER (
            ORDER BY month_start
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) AS trailing_3_month_avg_loss
    FROM monthly
)
SELECT
    month_start,
    monthly_fraud_loss,
    confirmed_fraud_count,
    prior_month_loss,
    monthly_fraud_loss - prior_month_loss AS change_vs_prior_month,
    100.0 * (monthly_fraud_loss - prior_month_loss)
        / NULLIF(prior_month_loss, 0) AS pct_change_vs_prior_month,
    trailing_3_month_avg_loss
FROM trend
ORDER BY month_start;
