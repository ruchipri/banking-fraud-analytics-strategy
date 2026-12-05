-- ACH fraud performance by customer tenure.
-- New = less than 6 months; Established = 6 months or more.
-- Claims are aggregated before joining to preserve transaction grain.
WITH claims_by_transaction AS (
    SELECT
        transaction_id,
        MAX(CASE WHEN confirmed_fraud THEN 1 ELSE 0 END) AS confirmed_fraud,
        SUM(CASE WHEN confirmed_fraud THEN fraud_loss ELSE 0 END) AS fraud_loss
    FROM fraud_claims
    GROUP BY transaction_id
),
population AS (
    SELECT
        t.transaction_id,
        t.amount,
        CASE
            WHEN cu.tenure_months < 6 THEN 'NEW (<6 MONTHS)'
            ELSE 'ESTABLISHED (6+ MONTHS)'
        END AS tenure_segment,
        COALESCE(c.confirmed_fraud, 0) AS confirmed_fraud,
        COALESCE(c.fraud_loss, 0) AS fraud_loss
    FROM transactions t
    JOIN customers cu
        ON t.customer_id = cu.customer_id
    LEFT JOIN claims_by_transaction c
        ON t.transaction_id = c.transaction_id
    WHERE UPPER(t.product_type) = 'ACH'
)
SELECT
    tenure_segment,
    COUNT(*) AS transaction_count,
    SUM(amount) AS transaction_amount,
    SUM(confirmed_fraud) AS confirmed_fraud_count,
    SUM(fraud_loss) AS confirmed_fraud_loss,
    100.0 * SUM(confirmed_fraud) / NULLIF(COUNT(*), 0) AS fraud_rate_pct
FROM population
GROUP BY tenure_segment
ORDER BY tenure_segment;
