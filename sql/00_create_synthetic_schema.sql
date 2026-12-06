-- Synthetic training schema for Snowflake (complete multi-rail reference DDL).
-- Run in a sandbox database/schema only. All records are fictional.
-- For the Snowflake ACH quick start with sample rows, run sql/00_setup_synthetic_data.sql.
-- For the primary Databricks workspace execution (including Wire & Zelle), use databricks/00_setup_synthetic_data.sql and databricks/01_setup_wire_zelle_data.sql.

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
    device_fingerprint VARCHAR,
    sub_product VARCHAR,
    channel VARCHAR,
    currency VARCHAR,
    is_first_time_beneficiary BOOLEAN
);

CREATE OR REPLACE TABLE fraud_claims (
    transaction_id VARCHAR,
    confirmed_fraud BOOLEAN,
    fraud_loss NUMBER(18,2),
    claim_type VARCHAR,
    claim_date DATE,
    recovery_amount NUMBER(18,2),
    liability_party VARCHAR
);

CREATE OR REPLACE TABLE customers (
    customer_id VARCHAR,
    tenure_months NUMBER,
    risk_segment VARCHAR,
    customer_status VARCHAR,
    customer_type VARCHAR,
    age_band VARCHAR,
    avg_monthly_outbound_amount NUMBER(18,2)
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
    device_fingerprint VARCHAR,
    event_channel VARCHAR,
    risk_flag VARCHAR
);

CREATE OR REPLACE TABLE forecast_results (
    period_start DATE,
    actual_loss NUMBER(18,2),
    forecast_loss NUMBER(18,2)
);

CREATE OR REPLACE TABLE wire_details (
    transaction_id VARCHAR,
    wire_direction VARCHAR,
    wire_scope VARCHAR,
    beneficiary_name VARCHAR,
    beneficiary_bank_name VARCHAR,
    beneficiary_country VARCHAR,
    beneficiary_routing_or_swift VARCHAR,
    purpose_of_wire VARCHAR,
    callback_verified BOOLEAN,
    callback_outcome VARCHAR,
    beneficiary_instructions_changed_flag BOOLEAN,
    recall_requested BOOLEAN,
    recall_outcome VARCHAR
);

CREATE OR REPLACE TABLE zelle_details (
    transaction_id VARCHAR,
    sender_enrolled_days NUMBER,
    recipient_token VARCHAR,
    recipient_token_type VARCHAR,
    recipient_token_age_days NUMBER,
    recipient_bank_id VARCHAR,
    is_me_to_me_claim BOOLEAN,
    scam_warning_shown BOOLEAN,
    scam_warning_action VARCHAR,
    active_call_detected BOOLEAN
);

CREATE OR REPLACE TABLE payee_registry (
    recipient_id VARCHAR,
    rail VARCHAR,
    first_seen_date DATE,
    external_bank_type VARCHAR,
    prior_fraud_reports_count NUMBER,
    is_known_mule_or_watchlist BOOLEAN
);

CREATE OR REPLACE TABLE rule_metadata (
    rule_id VARCHAR,
    rail VARCHAR,
    rule_name VARCHAR,
    rule_action VARCHAR,
    control_type VARCHAR,
    description VARCHAR
);
