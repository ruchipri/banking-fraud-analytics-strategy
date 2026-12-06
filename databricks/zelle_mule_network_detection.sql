-- Exercise 8.2: Fan-In Mule Token Ring & Watchlist Network Detection (Databricks SQL)
-- Case Study 08: Q4 Zelle Bank-Impersonator Scam Wave
--
-- Self-check checkpoints:
--   - TOK_PHONE_991 (FI_FINTECH_09, age 4-9d, watchlist=TRUE): 3 distinct senders, 4 tx, 4 fraud, $4,600 net realized ($1,500 prevented)
--   - TOK_EMAIL_882 (FI_FINTECH_09, age 2-6d, watchlist=TRUE): 2 distinct senders, 3 tx, 3 fraud, $1,950 net realized ($1,450 prevented)
--   - Benign multi-sender family tokens (TOK_PHONE_101, TOK_PHONE_107): 2 senders each, 540-600d age, $0 fraud
--   - Combined: the 2 mule tokens account for 7 of 8 Zelle fraud txs and $6,550 / $7,200 (90.97%) of net realized loss.

WITH claims_by_transaction AS (
    SELECT
        transaction_id,
        MAX(CASE WHEN confirmed_fraud THEN 1 ELSE 0 END) AS confirmed_fraud,
        SUM(CASE WHEN liability_party = 'PREVENTED' THEN fraud_loss ELSE 0 END) AS prevented_amount,
        SUM(CASE WHEN liability_party <> 'PREVENTED' THEN fraud_loss - COALESCE(recovery_amount, 0) ELSE 0 END) AS net_realized_loss
    FROM fraud_claims
    GROUP BY transaction_id
),
token_activity AS (
    SELECT
        z.recipient_token,
        z.recipient_token_type,
        z.recipient_bank_id,
        pr.external_bank_type,
        z.recipient_token_age_days,
        pr.prior_fraud_reports_count,
        pr.is_known_mule_or_watchlist,
        t.customer_id,
        t.transaction_id,
        t.amount,
        COALESCE(c.confirmed_fraud, 0) AS confirmed_fraud,
        COALESCE(c.prevented_amount, 0) AS prevented_amount,
        COALESCE(c.net_realized_loss, 0) AS net_realized_loss
    FROM transactions t
    JOIN zelle_details z
        ON t.transaction_id = z.transaction_id
    LEFT JOIN payee_registry pr
        ON z.recipient_token = pr.recipient_id
       AND pr.rail = 'ZELLE'
    LEFT JOIN claims_by_transaction c
        ON t.transaction_id = c.transaction_id
    WHERE UPPER(t.product_type) = 'ZELLE'
)
SELECT
    recipient_token,
    recipient_token_type,
    recipient_bank_id,
    external_bank_type,
    is_known_mule_or_watchlist,
    prior_fraud_reports_count
    -- TODO: Add MIN(recipient_token_age_days) AS min_token_age_days,
    --       COUNT(DISTINCT customer_id) AS distinct_senders,
    --       COUNT(*) AS total_tx_count,
    --       SUM(confirmed_fraud) AS confirmed_fraud_tx_count,
    --       SUM(amount) AS total_sent_volume,
    --       SUM(prevented_amount) AS prevented_amount,
    --       SUM(net_realized_loss) AS net_realized_loss
FROM token_activity
GROUP BY
    recipient_token, recipient_token_type, recipient_bank_id,
    external_bank_type, is_known_mule_or_watchlist, prior_fraud_reports_count
-- TODO: Filter with HAVING COUNT(DISTINCT customer_id) >= 2 OR is_known_mule_or_watchlist = TRUE
ORDER BY recipient_token;
