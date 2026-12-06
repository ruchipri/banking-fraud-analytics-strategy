-- Databricks SQL setup: all data below is fictional.
-- Select your catalog/schema in Databricks SQL Editor, then run this script.
-- Use a sandbox schema. CREATE OR REPLACE resets these core sample tables.
-- Run databricks/01_setup_wire_zelle_data.sql afterward to add Wire & Zelle scenarios.

CREATE OR REPLACE TABLE transactions (
    transaction_id STRING,
    customer_id STRING,
    amount DECIMAL(18,2),
    product_type STRING,
    decision STRING,
    rule_id STRING,
    transaction_date TIMESTAMP,
    ip_address STRING,
    destination STRING,
    destination_account STRING,
    device_fingerprint STRING,
    sub_product STRING,
    channel STRING,
    currency STRING,
    is_first_time_beneficiary BOOLEAN
);

CREATE OR REPLACE TABLE fraud_claims (
    transaction_id STRING,
    confirmed_fraud BOOLEAN,
    fraud_loss DECIMAL(18,2),
    claim_type STRING,
    claim_date DATE,
    recovery_amount DECIMAL(18,2),
    liability_party STRING
);

CREATE OR REPLACE TABLE customers (
    customer_id STRING,
    tenure_months INT,
    risk_segment STRING,
    customer_status STRING,
    customer_type STRING,
    age_band STRING,
    avg_monthly_outbound_amount DECIMAL(18,2)
);

CREATE OR REPLACE TABLE transaction_reviews (
    transaction_id STRING,
    final_outcome STRING
);

CREATE OR REPLACE TABLE customer_events (
    customer_id STRING,
    event_type STRING,
    event_timestamp TIMESTAMP,
    ip_address STRING,
    device_fingerprint STRING,
    event_channel STRING,
    risk_flag STRING
);

CREATE OR REPLACE TABLE forecast_results (
    period_start DATE,
    actual_loss DECIMAL(18,2),
    forecast_loss DECIMAL(18,2)
);

INSERT INTO transactions (
    transaction_id, customer_id, amount, product_type, decision, rule_id,
    transaction_date, ip_address, destination, destination_account,
    device_fingerprint, sub_product, channel, currency, is_first_time_beneficiary
) VALUES
('TX001', 'C001', 250.00, 'ACH', 'APPROVED', 'R202', TIMESTAMP '2026-10-01 09:00:00', '192.0.2.2', 'DEST02', 'ACCT002', 'DEV002', 'ACH_DEBIT', 'ONLINE', 'USD', FALSE),
('TX002', 'C002', 480.00, 'ACH', 'APPROVED', 'R303', TIMESTAMP '2026-10-01 11:00:00', '192.0.2.3', 'DEST03', 'ACCT003', 'DEV003', 'ACH_DEBIT', 'MOBILE', 'USD', FALSE),
('TX003', 'C003', 1200.00, 'ACH', 'DECLINED', 'R101', TIMESTAMP '2026-10-01 14:00:00', '192.0.2.4', 'DEST04', 'ACCT004', 'DEV004', 'ACH_DEBIT', 'ONLINE', 'USD', TRUE),
('TX004', 'C004', 2200.00, 'ACH', 'APPROVED', 'R202', TIMESTAMP '2026-10-02 09:00:00', '192.0.2.5', 'DEST05', 'ACCT005', 'DEV005', 'ACH_DEBIT', 'ONLINE', 'USD', FALSE),
('TX005', 'C005', 650.00, 'ACH', 'DECLINED', 'R303', TIMESTAMP '2026-10-02 11:00:00', '192.0.2.6', 'DEST06', 'ACCT006', 'DEV006', 'ACH_DEBIT', 'ONLINE', 'USD', TRUE),
('TX006', 'C006', 900.00, 'ACH', 'APPROVED', 'R101', TIMESTAMP '2026-10-02 14:00:00', '192.0.2.7', 'DEST07', 'ACCT007', 'DEV007', 'ACH_DEBIT', 'MOBILE', 'USD', FALSE),
('TX007', 'C007', 3100.00, 'ACH', 'APPROVED', 'R202', TIMESTAMP '2026-10-03 09:00:00', '192.0.2.8', 'DEST01', 'ACCT008', 'DEV008', 'ACH_DEBIT', 'ONLINE', 'USD', FALSE),
('TX008', 'C008', 2500.00, 'ACH', 'REVIEW', 'R303', TIMESTAMP '2026-10-03 11:00:00', '192.0.2.1', 'DEST02', 'ACCT009', 'DEV009', 'ACH_DEBIT', 'ONLINE', 'USD', TRUE),
('TX009', 'C009', 1800.00, 'ACH', 'REVIEW', 'R101', TIMESTAMP '2026-10-03 14:00:00', '192.0.2.2', 'DEST03', 'ACCT001', 'DEV010', 'ACH_DEBIT', 'ONLINE', 'USD', TRUE),
('TX010', 'C010', 700.00, 'ACH', 'APPROVED', 'R202', TIMESTAMP '2026-10-04 09:00:00', '192.0.2.3', 'DEST04', 'ACCT002', 'DEV001', 'ACH_DEBIT', 'MOBILE', 'USD', FALSE),
('TX011', 'C011', 5200.00, 'ACH', 'APPROVED', 'R303', TIMESTAMP '2026-10-04 11:00:00', '192.0.2.4', 'DEST05', 'ACCT003', 'DEV002', 'ACH_DEBIT', 'ONLINE', 'USD', FALSE),
('TX012', 'C012', 350.00, 'ACH', 'APPROVED', 'R101', TIMESTAMP '2026-10-04 14:00:00', '192.0.2.5', 'DEST06', 'ACCT004', 'DEV003', 'ACH_DEBIT', 'ONLINE', 'USD', FALSE),
('TX013', 'C001', 250.00, 'ACH', 'APPROVED', 'R202', TIMESTAMP '2026-11-01 09:00:00', '192.0.2.6', 'DEST07', 'ACCT005', 'DEV004', 'ACH_DEBIT', 'ONLINE', 'USD', FALSE),
('TX014', 'C002', 800.00, 'ACH', 'DECLINED', 'R303', TIMESTAMP '2026-11-01 11:00:00', '192.0.2.7', 'DEST01', 'ACCT006', 'DEV005', 'ACH_DEBIT', 'MOBILE', 'USD', TRUE),
('TX015', 'C003', 1200.00, 'ACH', 'APPROVED', 'R101', TIMESTAMP '2026-11-01 14:00:00', '192.0.2.8', 'DEST02', 'ACCT007', 'DEV006', 'ACH_DEBIT', 'ONLINE', 'USD', FALSE),
('TX016', 'C004', 2200.00, 'ACH', 'DECLINED', 'R202', TIMESTAMP '2026-11-02 09:00:00', '192.0.2.1', 'DEST03', 'ACCT008', 'DEV007', 'ACH_DEBIT', 'ONLINE', 'USD', TRUE),
('TX017', 'C005', 650.00, 'ACH', 'APPROVED', 'R303', TIMESTAMP '2026-11-02 11:00:00', '192.0.2.2', 'DEST04', 'ACCT009', 'DEV008', 'ACH_DEBIT', 'ONLINE', 'USD', FALSE),
('TX018', 'C006', 900.00, 'ACH', 'APPROVED', 'R101', TIMESTAMP '2026-11-02 14:00:00', '192.0.2.3', 'DEST05', 'ACCT001', 'DEV009', 'ACH_DEBIT', 'MOBILE', 'USD', FALSE),
('TX019', 'C007', 3100.00, 'ACH', 'APPROVED', 'R202', TIMESTAMP '2026-11-03 09:00:00', '192.0.2.4', 'DEST06', 'ACCT002', 'DEV010', 'ACH_DEBIT', 'ONLINE', 'USD', FALSE),
('TX020', 'C008', 4200.00, 'ACH', 'APPROVED', 'R303', TIMESTAMP '2026-11-03 11:00:00', '198.51.100.88', 'DEST07', 'ACCT003', 'DEV_NEW_008', 'ACH_DEBIT', 'ONLINE', 'USD', TRUE),
('TX021', 'C009', 1800.00, 'ACH', 'APPROVED', 'R101', TIMESTAMP '2026-11-03 14:00:00', '192.0.2.6', 'DEST01', 'ACCT004', 'DEV002', 'ACH_DEBIT', 'ONLINE', 'USD', FALSE),
('TX022', 'C010', 700.00, 'ACH', 'REVIEW', 'R202', TIMESTAMP '2026-11-04 09:00:00', '192.0.2.7', 'DEST02', 'ACCT005', 'DEV003', 'ACH_DEBIT', 'MOBILE', 'USD', TRUE),
('TX023', 'C011', 5200.00, 'ACH', 'APPROVED', 'R303', TIMESTAMP '2026-11-04 11:00:00', '192.0.2.8', 'DEST03', 'ACCT006', 'DEV004', 'ACH_DEBIT', 'ONLINE', 'USD', FALSE),
('TX024', 'C012', 350.00, 'ACH', 'APPROVED', 'R101', TIMESTAMP '2026-11-04 14:00:00', '192.0.2.1', 'DEST04', 'ACCT007', 'DEV005', 'ACH_DEBIT', 'ONLINE', 'USD', FALSE),
('TX025', 'C001', 250.00, 'ACH', 'APPROVED', 'R202', TIMESTAMP '2026-12-01 09:00:00', '192.0.2.2', 'DEST05', 'ACCT008', 'DEV006', 'ACH_DEBIT', 'ONLINE', 'USD', FALSE),
('TX026', 'C002', 480.00, 'ACH', 'APPROVED', 'R303', TIMESTAMP '2026-12-01 11:00:00', '192.0.2.3', 'DEST06', 'ACCT009', 'DEV007', 'ACH_DEBIT', 'MOBILE', 'USD', FALSE),
('TX027', 'C003', 1500.00, 'ACH', 'DECLINED', 'R101', TIMESTAMP '2026-12-01 14:00:00', '192.0.2.4', 'DEST07', 'ACCT001', 'DEV008', 'ACH_DEBIT', 'ONLINE', 'USD', TRUE),
('TX028', 'C004', 2200.00, 'ACH', 'APPROVED', 'R202', TIMESTAMP '2026-12-02 09:00:00', '192.0.2.5', 'DEST01', 'ACCT002', 'DEV009', 'ACH_DEBIT', 'ONLINE', 'USD', FALSE),
('TX029', 'C005', 650.00, 'ACH', 'DECLINED', 'R303', TIMESTAMP '2026-12-02 11:00:00', '192.0.2.6', 'DEST02', 'ACCT003', 'DEV010', 'ACH_DEBIT', 'ONLINE', 'USD', TRUE),
('TX030', 'C006', 900.00, 'ACH', 'APPROVED', 'R101', TIMESTAMP '2026-12-02 14:00:00', '192.0.2.7', 'DEST03', 'ACCT004', 'DEV001', 'ACH_DEBIT', 'MOBILE', 'USD', FALSE),
('TX031', 'C007', 3100.00, 'ACH', 'APPROVED', 'R202', TIMESTAMP '2026-12-03 09:00:00', '192.0.2.8', 'DEST04', 'ACCT005', 'DEV002', 'ACH_DEBIT', 'ONLINE', 'USD', FALSE),
('TX032', 'C008', 450.00, 'ACH', 'REVIEW', 'R303', TIMESTAMP '2026-12-03 11:00:00', '192.0.2.1', 'DEST05', 'ACCT006', 'DEV003', 'ACH_DEBIT', 'ONLINE', 'USD', TRUE),
('TX033', 'C009', 1800.00, 'ACH', 'APPROVED', 'R101', TIMESTAMP '2026-12-03 14:00:00', '192.0.2.2', 'DEST06', 'ACCT007', 'DEV004', 'ACH_DEBIT', 'ONLINE', 'USD', FALSE),
('TX034', 'C010', 3800.00, 'ACH', 'REVIEW', 'R202', TIMESTAMP '2026-12-04 09:00:00', '192.0.2.3', 'DEST07', 'ACCT008', 'DEV005', 'ACH_DEBIT', 'MOBILE', 'USD', TRUE),
('TX035', 'C011', 5200.00, 'ACH', 'APPROVED', 'R303', TIMESTAMP '2026-12-04 11:00:00', '192.0.2.4', 'DEST01', 'ACCT009', 'DEV006', 'ACH_DEBIT', 'ONLINE', 'USD', FALSE),
('TX036', 'C012', 350.00, 'ACH', 'APPROVED', 'R101', TIMESTAMP '2026-12-04 14:00:00', '192.0.2.5', 'DEST02', 'ACCT001', 'DEV007', 'ACH_DEBIT', 'ONLINE', 'USD', FALSE);

INSERT INTO fraud_claims (
    transaction_id, confirmed_fraud, fraud_loss, claim_type, claim_date, recovery_amount, liability_party
) VALUES
('TX003', TRUE, 700.00, 'UNAUTHORIZED_ATO', DATE '2026-10-03', 0.00, 'PREVENTED'),
('TX003', TRUE, 500.00, 'UNAUTHORIZED_ATO', DATE '2026-10-03', 0.00, 'PREVENTED'),
('TX008', TRUE, 2500.00, 'UNAUTHORIZED_ATO', DATE '2026-10-06', 0.00, 'BANK'),
('TX014', TRUE, 800.00, 'UNAUTHORIZED_ATO', DATE '2026-11-02', 0.00, 'PREVENTED'),
('TX020', TRUE, 4200.00, 'UNAUTHORIZED_ATO', DATE '2026-11-05', 0.00, 'BANK'),
('TX027', TRUE, 1500.00, 'UNAUTHORIZED_ATO', DATE '2026-12-03', 0.00, 'PREVENTED'),
('TX034', TRUE, 3800.00, 'UNAUTHORIZED_ATO', DATE '2026-12-07', 0.00, 'BANK');

INSERT INTO customers (
    customer_id, tenure_months, risk_segment, customer_status,
    customer_type, age_band, avg_monthly_outbound_amount
) VALUES
('C001', 2, 'NEW', 'ACTIVE', 'CONSUMER', '18-34', 500.00),
('C002', 4, 'NEW', 'ACTIVE', 'CONSUMER', '35-54', 750.00),
('C003', 8, 'STANDARD', 'ACTIVE', 'CONSUMER', '35-54', 1400.00),
('C004', 12, 'STANDARD', 'ACTIVE', 'CONSUMER', '55-64', 2400.00),
('C005', 18, 'ESTABLISHED', 'ACTIVE', 'CONSUMER', '35-54', 900.00),
('C006', 24, 'ESTABLISHED', 'ACTIVE', 'CONSUMER', '55-64', 1200.00),
('C007', 2, 'NEW', 'ACTIVE', 'CONSUMER', '35-54', 2800.00),
('C008', 4, 'NEW', 'ACTIVE', 'CONSUMER', '18-34', 1100.00),
('C009', 8, 'STANDARD', 'ACTIVE', 'CONSUMER', '35-54', 1900.00),
('C010', 12, 'STANDARD', 'ACTIVE', 'CONSUMER', '55-64', 1500.00),
('C011', 18, 'ESTABLISHED', 'ACTIVE', 'CONSUMER', '55-64', 4000.00),
('C012', 24, 'ESTABLISHED', 'ACTIVE', 'CONSUMER', '18-34', 600.00);

INSERT INTO transaction_reviews (transaction_id, final_outcome) VALUES
('TX001', 'LEGITIMATE'),
('TX002', 'LEGITIMATE'),
('TX003', 'FRAUD'),
('TX004', 'LEGITIMATE'),
('TX005', 'LEGITIMATE'),
('TX006', 'LEGITIMATE'),
('TX007', 'LEGITIMATE'),
('TX008', 'FRAUD'),
('TX009', 'LEGITIMATE'),
('TX010', 'LEGITIMATE'),
('TX011', 'LEGITIMATE'),
('TX012', 'LEGITIMATE'),
('TX013', 'LEGITIMATE'),
('TX014', 'FRAUD'),
('TX015', 'LEGITIMATE'),
('TX016', 'LEGITIMATE'),
('TX017', 'LEGITIMATE'),
('TX018', 'LEGITIMATE'),
('TX019', 'LEGITIMATE'),
('TX020', 'FRAUD'),
('TX021', 'LEGITIMATE'),
('TX022', 'LEGITIMATE'),
('TX023', 'LEGITIMATE'),
('TX024', 'LEGITIMATE'),
('TX025', 'LEGITIMATE'),
('TX026', 'LEGITIMATE'),
('TX027', 'FRAUD'),
('TX028', 'LEGITIMATE'),
('TX029', 'LEGITIMATE'),
('TX030', 'LEGITIMATE'),
('TX031', 'LEGITIMATE'),
('TX032', 'LEGITIMATE'),
('TX033', 'LEGITIMATE'),
('TX034', 'FRAUD'),
('TX035', 'LEGITIMATE'),
('TX036', 'LEGITIMATE');

INSERT INTO customer_events (
    customer_id, event_type, event_timestamp, ip_address, device_fingerprint, event_channel, risk_flag
) VALUES
('C008', 'LOGIN', TIMESTAMP '2026-11-03 10:15:00', '198.51.100.88', 'DEV_NEW_008', 'WEB', 'NEW_DEVICE'),
('C008', 'PASSWORD_RESET', TIMESTAMP '2026-11-03 10:20:00', '198.51.100.88', 'DEV_NEW_008', 'WEB', 'NEW_DEVICE'),
('C008', 'ADD_PAYEE', TIMESTAMP '2026-11-03 10:35:00', '198.51.100.88', 'DEV_NEW_008', 'WEB', 'NEW_DEVICE'),
('C008', 'LOGIN', TIMESTAMP '2026-11-01 08:00:00', '192.0.2.8', 'DEV008', 'MOBILE', 'NORMAL'),
('C002', 'LOGIN', TIMESTAMP '2026-11-01 10:00:00', '192.0.2.2', 'DEV005', 'MOBILE', 'NORMAL');

INSERT INTO forecast_results (period_start, actual_loss, forecast_loss) VALUES
(DATE '2026-01-01', 2800.00, 3000.00),
(DATE '2026-02-01', 3200.00, 3100.00),
(DATE '2026-03-01', 3500.00, 3400.00),
(DATE '2026-04-01', 4100.00, 3800.00),
(DATE '2026-05-01', 3900.00, 4000.00),
(DATE '2026-06-01', 4700.00, 4300.00);

-- Basic validation: expected row counts are 36 transactions, 7 claim rows,
-- 12 customers, 36 reviews, 5 events, and 6 forecast periods.
SELECT 'transactions' AS table_name, COUNT(*) AS row_count FROM transactions
UNION ALL SELECT 'fraud_claims', COUNT(*) FROM fraud_claims
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'transaction_reviews', COUNT(*) FROM transaction_reviews
UNION ALL SELECT 'customer_events', COUNT(*) FROM customer_events
UNION ALL SELECT 'forecast_results', COUNT(*) FROM forecast_results;
