-- Daily ACH fraud-loss anomaly screen for November 2026.
-- Uses prior observed days only; Z-scores are investigation signals, not fraud labels.
WITH claims_by_transaction AS (
 SELECT transaction_id,
        MAX(IFF(confirmed_fraud,1,0)) AS confirmed_fraud,
        SUM(IFF(confirmed_fraud,fraud_loss,0)) AS fraud_loss
 FROM fraud_claims GROUP BY transaction_id
),
daily AS (
 SELECT TO_DATE(t.transaction_date) AS day,
        SUM(COALESCE(c.fraud_loss,0)) AS daily_loss
 FROM transactions t LEFT JOIN claims_by_transaction c
   ON t.transaction_id=c.transaction_id
 WHERE UPPER(t.product_type)='ACH'
   AND t.transaction_date >= '2026-11-01'::TIMESTAMP_NTZ
   AND t.transaction_date < '2026-12-01'::TIMESTAMP_NTZ
 GROUP BY 1
),
baseline AS (
 SELECT day, daily_loss,
        AVG(daily_loss) OVER (ORDER BY day ROWS BETWEEN 3 PRECEDING AND 1 PRECEDING) AS prior_avg,
        STDDEV_SAMP(daily_loss) OVER (ORDER BY day ROWS BETWEEN 3 PRECEDING AND 1 PRECEDING) AS prior_stddev
 FROM daily
)
SELECT day, daily_loss, prior_avg, prior_stddev,
       (daily_loss-prior_avg)/NULLIF(prior_stddev,0) AS z_score,
       CASE
           WHEN prior_stddev IS NULL OR prior_stddev = 0 THEN 'INSUFFICIENT_HISTORY'
           WHEN (daily_loss-prior_avg)/NULLIF(prior_stddev,0) >= 2 THEN 'INVESTIGATE_SPIKE'
           ELSE 'NO_SPIKE_FLAG'
       END AS screening_result
FROM baseline ORDER BY day;
