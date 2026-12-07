-- Fan-in mule token ring and watchlist network detection for Zelle (Databricks SQL)
-- Case Study 08: Zelle Impersonator Scam & Mule Network Analysis
--
-- Identifies recipient tokens receiving transfers from >= 2 distinct senders or flagged on watchlist,
-- and contrasts fresh fintech mule tokens against benign long-tenured family shared tokens.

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
        COALESCE(pr.prior_fraud_reports_count, 0) AS prior_fraud_reports_count,
        COALESCE(pr.is_known_mule_or_watchlist, FALSE) AS is_known_mule_or_watchlist,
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
       AND UPPER(pr.rail) = 'ZELLE'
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
    prior_fraud_reports_count,
    MIN(recipient_token_age_days) AS min_token_age_days,
    COUNT(DISTINCT customer_id) AS distinct_senders,
    COUNT(*) AS total_tx_count,
    SUM(confirmed_fraud) AS confirmed_fraud_tx_count,
    SUM(amount) AS total_sent_volume,
    SUM(prevented_amount) AS prevented_amount,
    SUM(net_realized_loss) AS net_realized_loss,
    CASE
        WHEN is_known_mule_or_watchlist OR MIN(recipient_token_age_days) < 14
            THEN 'MULE_RING_PRIORITY'
        ELSE 'BENIGN_MULTI_SENDER'
    END AS risk_classification
FROM token_activity
GROUP BY
    recipient_token,
    recipient_token_type,
    recipient_bank_id,
    external_bank_type,
    is_known_mule_or_watchlist,
    prior_fraud_reports_count
HAVING COUNT(DISTINCT customer_id) >= 2 OR is_known_mule_or_watchlist = TRUE
ORDER BY net_realized_loss DESC, distinct_senders DESC, recipient_token;
