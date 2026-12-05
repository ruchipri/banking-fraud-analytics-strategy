-- Illustrative linear trend forecast using monthly confirmed ACH loss.
-- Three sample months are intentionally small: this demonstrates syntax, not a production model.
WITH claims_by_transaction AS (
 SELECT transaction_id,
        MAX(CASE WHEN confirmed_fraud THEN 1 ELSE 0 END) AS confirmed_fraud,
        SUM(CASE WHEN confirmed_fraud THEN fraud_loss ELSE 0 END) AS fraud_loss
 FROM fraud_claims GROUP BY transaction_id
),
monthly AS (
 SELECT DATE_TRUNC('MONTH', t.transaction_date) AS month_start,
        SUM(COALESCE(c.fraud_loss,0)) AS actual_loss
 FROM transactions t LEFT JOIN claims_by_transaction c
   ON t.transaction_id=c.transaction_id
 WHERE UPPER(t.product_type)='ACH'
 GROUP BY 1
),
indexed AS (
 SELECT month_start, actual_loss,
        ROW_NUMBER() OVER (ORDER BY month_start) AS month_number
 FROM monthly
),
model AS (
 SELECT REGR_SLOPE(actual_loss,month_number) AS slope,
        REGR_INTERCEPT(actual_loss,month_number) AS intercept,
        REGR_R2(actual_loss,month_number) AS r_squared,
        MAX(month_number)+1 AS next_month_number
 FROM indexed
)
SELECT ADD_MONTHS((SELECT CAST(MAX(month_start) AS DATE) FROM indexed), CAST(next_month_number - 1 AS INT)) AS forecast_month,
       slope, intercept, r_squared,
       slope*next_month_number+intercept AS forecast_loss
FROM model;
