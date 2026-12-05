-- Illustrative ATO event sequence within 30 minutes.
-- Assumed customer_events.event_type values include LOGIN,
-- PASSWORD_RESET, ADD_PAYEE. Transactions are matched after payee addition.
-- This is a candidate-generation query, not an automatic fraud decision.

WITH resets AS (
    SELECT customer_id, event_timestamp AS reset_time, device_fingerprint, ip_address
    FROM customer_events
    WHERE UPPER(event_type) = 'PASSWORD_RESET'
),
payees AS (
    SELECT customer_id, event_timestamp AS payee_time, device_fingerprint, ip_address
    FROM customer_events
    WHERE UPPER(event_type) = 'ADD_PAYEE'
),
candidate_sequences AS (
    SELECT
        r.customer_id,
        r.reset_time,
        p.payee_time,
        r.device_fingerprint AS reset_device,
        p.device_fingerprint AS payee_device,
        p.ip_address AS payee_ip
    FROM resets r
    JOIN payees p
      ON r.customer_id = p.customer_id
     AND p.payee_time >= r.reset_time
     AND p.payee_time < DATEADD(minute, 30, r.reset_time)
)
SELECT
    s.customer_id,
    s.reset_time,
    s.payee_time,
    t.transaction_id,
    t.amount,
    t.transaction_date,
    s.reset_device,
    s.payee_device,
    s.payee_ip
FROM candidate_sequences s
JOIN transactions t
  ON t.customer_id = s.customer_id
 AND t.transaction_date >= s.payee_time
 AND t.transaction_date < DATEADD(minute, 30, s.payee_time)
WHERE UPPER(t.product_type) = 'ACH'
ORDER BY s.customer_id, t.transaction_date;
