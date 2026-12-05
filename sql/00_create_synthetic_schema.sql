-- Synthetic training schema for Snowflake.
-- Run in a sandbox database/schema only. All records are fictional.
CREATE OR REPLACE TABLE transactions (
    transaction_id VARCHAR NOT NULL,
    customer_id VARCHAR NOT NULL,
    amount NUMBER(18,2),
    product_type VARCHAR,
    decision VARCHAR,
    rule_id VARCHAR,
    transaction_date TIMESTAMP_NTZ,
    ip_address VARCHAR,
    destination VARCHAR,
    destination_account VARCHAR,
    device_fingerprint VARCHAR
);

CREATE OR REPLACE TABLE fraud_claims (
    transaction_id VARCHAR,
    confirmed_fraud BOOLEAN,
    fraud_loss NUMBER(18,2)
);

CREATE OR REPLACE TABLE customers (
    customer_id VARCHAR,
    tenure_months NUMBER,
    risk_segment VARCHAR,
    customer_status VARCHAR
);

CREATE OR REPLACE TABLE transaction_reviews (
    transaction_id VARCHAR,
    final_outcome VARCHAR
);

CREATE OR REPLACE TABLE customer_events (
    customer_id VARCHAR,
    event_type VARCHAR,
    event_timestamp TIMESTAMP_NTZ,
    ip_address VARCHAR,
    device_fingerprint VARCHAR
);
