-- Databricks SQL setup: Wire Fraud & Zelle Fraud extension dataset (all data is fictional).
-- Prerequisites: run databricks/00_setup_synthetic_data.sql in the same catalog/schema first.
-- Safe to rerun: replaces the 4 new detail/reference tables and resets only WIRE/ZELLE rows in core tables.

-- ============================================================================
-- 1. New rail-specific and reference tables
-- ============================================================================


CREATE OR REPLACE TABLE wire_details (
    transaction_id STRING,
    wire_direction STRING,
    wire_scope STRING,
    beneficiary_name STRING,
    beneficiary_bank_name STRING,
    beneficiary_country STRING,
    beneficiary_routing_or_swift STRING,
    purpose_of_wire STRING,
    callback_verified BOOLEAN,
    callback_outcome STRING,
    beneficiary_instructions_changed_flag BOOLEAN,
    recall_requested BOOLEAN,
    recall_outcome STRING
);

CREATE OR REPLACE TABLE zelle_details (
    transaction_id STRING,
    sender_enrolled_days INT,
    recipient_token STRING,
    recipient_token_type STRING,
    recipient_token_age_days INT,
    recipient_bank_id STRING,
    is_me_to_me_claim BOOLEAN,
    scam_warning_shown BOOLEAN,
    scam_warning_action STRING,
    active_call_detected BOOLEAN
);

CREATE OR REPLACE TABLE payee_registry (
    recipient_id STRING,
    rail STRING,
    first_seen_date DATE,
    external_bank_type STRING,
    prior_fraud_reports_count INT,
    is_known_mule_or_watchlist BOOLEAN
);

CREATE OR REPLACE TABLE rule_metadata (
    rule_id STRING,
    rail STRING,
    rule_name STRING,
    rule_action STRING,
    control_type STRING,
    description STRING
);

-- ============================================================================
-- 2. Idempotent cleanup of Wire & Zelle records in shared core tables
-- ============================================================================

DELETE FROM fraud_claims WHERE transaction_id LIKE 'TXW%' OR transaction_id LIKE 'TXZ%';
DELETE FROM transaction_reviews WHERE transaction_id LIKE 'TXW%' OR transaction_id LIKE 'TXZ%';
DELETE FROM transactions WHERE product_type IN ('WIRE', 'ZELLE');
DELETE FROM customers WHERE customer_id IN (
    'C013', 'C014', 'C015', 'C016', 'C017', 'C018',
    'C019', 'C020', 'C021', 'C022', 'C023', 'C024'
);
DELETE FROM customer_events WHERE customer_id IN (
    'C013', 'C014', 'C015', 'C016', 'C017', 'C018',
    'C019', 'C020', 'C021', 'C022', 'C023', 'C024'
);

-- ============================================================================
-- 3. Rule metadata across ACH, WIRE, and ZELLE
-- ============================================================================

INSERT INTO rule_metadata (rule_id, rail, rule_name, rule_action, control_type, description) VALUES
('R101', 'ACH', 'ACH_NEW_PAYEE_DEVICE_RISK', 'DECLINE', 'PREVENTIVE', 'Blocks ACH transfers when new payee and elevated device/IP risk signals align'),
('R202', 'ACH', 'ACH_VELOCITY_ANOMALY_REVIEW', 'REVIEW', 'DETECTIVE', 'Routes unusual ACH amount or velocity transactions for manual analyst review'),
('R303', 'ACH', 'ACH_STATIC_AMOUNT_SCREEN', 'REVIEW_OR_DECLINE', 'THRESHOLD', 'Static dollar threshold control across ACH transactions'),
('W101', 'WIRE', 'WIRE_INTL_FIRST_TIME_HIGH_AMT', 'DECLINE', 'PREVENTIVE', 'Blocks or holds high-dollar international wires to first-time beneficiaries with changed instructions'),
('W202', 'WIRE', 'WIRE_BENEFICIARY_CHANGE_REVIEW', 'REVIEW', 'OPERATIONAL_CALLBACK', 'Flags first-time beneficiaries or changed wire instructions for mandatory out-of-band callback'),
('W303', 'WIRE', 'WIRE_FLAT_AMOUNT_THRESHOLD_25K', 'REVIEW_OR_DECLINE', 'THRESHOLD', 'Blunt flat $25,000 wire threshold regardless of customer baseline or recurring beneficiary history'),
('Z101', 'ZELLE', 'ZELLE_ATO_MFA_VELOCITY', 'DECLINE', 'PREVENTIVE', 'Blocks rapid Zelle cash-out after credential or MFA change on an unrecognized device'),
('Z202', 'ZELLE', 'ZELLE_NEW_TOKEN_ACTIVE_CALL', 'REVIEW', 'SCAM_INTERVENTION', 'Flags Zelle sends to newly registered tokens (<14 days) or during active-call coaching signals'),
('Z303', 'ZELLE', 'ZELLE_FIRST_TIME_OVER_500', 'REVIEW_OR_DECLINE', 'THRESHOLD', 'Blunt rule flagging first-time Zelle transfers >= $500 without scam or mule context');

-- ============================================================================
-- 4. New synthetic customers (C013-C018 Wire, C019-C024 Zelle)
-- ============================================================================

INSERT INTO customers (
    customer_id, tenure_months, risk_segment, customer_status,
    customer_type, age_band, avg_monthly_outbound_amount
) VALUES
('C013', 48, 'ESTABLISHED', 'ACTIVE', 'SMALL_BUSINESS', 'BUSINESS', 18000.00),
('C014', 36, 'ESTABLISHED', 'ACTIVE', 'CONSUMER', '65+', 2500.00),
('C015', 60, 'ESTABLISHED', 'ACTIVE', 'COMMERCIAL', 'BUSINESS', 45000.00),
('C016', 14, 'STANDARD', 'ACTIVE', 'CONSUMER', '35-54', 3000.00),
('C017', 4, 'NEW', 'ACTIVE', 'SMALL_BUSINESS', 'BUSINESS', 4000.00),
('C018', 72, 'ESTABLISHED', 'ACTIVE', 'CONSUMER', '65+', 1800.00),
('C019', 28, 'ESTABLISHED', 'ACTIVE', 'CONSUMER', '65+', 900.00),
('C020', 16, 'STANDARD', 'ACTIVE', 'CONSUMER', '35-54', 1400.00),
('C021', 3, 'NEW', 'ACTIVE', 'CONSUMER', '18-34', 600.00),
('C022', 42, 'ESTABLISHED', 'ACTIVE', 'CONSUMER', '55-64', 1200.00),
('C023', 9, 'STANDARD', 'ACTIVE', 'CONSUMER', '18-34', 800.00),
('C024', 22, 'ESTABLISHED', 'ACTIVE', 'CONSUMER', '35-54', 1500.00);


-- ============================================================================
-- 5. Payee / Beneficiary registry (Wire accounts & Zelle tokens)
-- ============================================================================

INSERT INTO payee_registry (
    recipient_id, rail, first_seen_date, external_bank_type, prior_fraud_reports_count, is_known_mule_or_watchlist
) VALUES
-- Wire beneficiaries
('WACCT_SUP_GB_01', 'WIRE', DATE '2024-05-10', 'TIER1_INTL', 0, FALSE),
('WACCT_DOM_PAY_02', 'WIRE', DATE '2025-01-15', 'TIER1_BANK', 0, FALSE),
('WACCT_DOM_TAX_03', 'WIRE', DATE '2025-03-20', 'TIER1_BANK', 0, FALSE),
('WACCT_BEC_MULE_04', 'WIRE', DATE '2026-10-12', 'REGIONAL_BANK', 2, TRUE),
('WACCT_DOM_SUP_05', 'WIRE', DATE '2024-08-01', 'TIER1_BANK', 0, FALSE),
('WACCT_SUP_CA_06', 'WIRE', DATE '2025-06-11', 'TIER1_INTL', 0, FALSE),
('WACCT_BEC_HK_07', 'WIRE', DATE '2026-10-20', 'OFFSHORE_INTL', 3, TRUE),
('WACCT_ESCROW_08', 'WIRE', DATE '2025-09-05', 'TIER1_BANK', 0, FALSE),
('WACCT_BEC_TITLE_09', 'WIRE', DATE '2026-11-06', 'REGIONAL_BANK', 1, TRUE),
('WACCT_DOM_SUP_10', 'WIRE', DATE '2024-11-19', 'TIER1_BANK', 0, FALSE),
('WACCT_FAMILY_11', 'WIRE', DATE '2025-04-02', 'CREDIT_UNION', 0, FALSE),
('WACCT_CRYPTO_HK_12', 'WIRE', DATE '2026-11-16', 'OFFSHORE_INTL', 4, TRUE),
('WACCT_SUP_DE_14', 'WIRE', DATE '2024-09-22', 'TIER1_INTL', 0, FALSE),
('WACCT_ATO_MX_15', 'WIRE', DATE '2026-12-05', 'OFFSHORE_INTL', 2, TRUE),
('WACCT_DOM_VENDOR_16', 'WIRE', DATE '2026-12-08', 'TIER1_BANK', 0, FALSE),
('WACCT_SCAM_INV_18', 'WIRE', DATE '2026-12-11', 'NEOBANK_FINTECH', 2, TRUE),
('WACCT_SUP_SG_19', 'WIRE', DATE '2026-12-14', 'TIER1_INTL', 0, FALSE),
-- Zelle recipient tokens
('TOK_PHONE_101', 'ZELLE', DATE '2024-03-14', 'TIER1_BANK', 0, FALSE),
('TOK_EMAIL_102', 'ZELLE', DATE '2025-07-08', 'TIER1_BANK', 0, FALSE),
('TOK_PHONE_103', 'ZELLE', DATE '2026-08-19', 'CREDIT_UNION', 0, FALSE),
('TOK_PHONE_991', 'ZELLE', DATE '2026-10-10', 'NEOBANK_FINTECH', 3, TRUE),
('TOK_EMAIL_106', 'ZELLE', DATE '2026-10-22', 'TIER1_BANK', 0, FALSE),
('TOK_PHONE_107', 'ZELLE', DATE '2025-02-17', 'TIER1_BANK', 0, FALSE),
('TOK_EMAIL_882', 'ZELLE', DATE '2026-11-12', 'NEOBANK_FINTECH', 1, TRUE),
('TOK_PHONE_110', 'ZELLE', DATE '2026-11-08', 'REGIONAL_BANK', 0, FALSE),
('TOK_EMAIL_112', 'ZELLE', DATE '2025-11-01', 'CREDIT_UNION', 0, FALSE),
('TOK_PHONE_115', 'ZELLE', DATE '2026-11-19', 'TIER1_BANK', 0, FALSE),
('TOK_EMAIL_119', 'ZELLE', DATE '2026-12-05', 'NEOBANK_FINTECH', 0, FALSE),
('TOK_PHONE_120', 'ZELLE', DATE '2026-12-06', 'REGIONAL_BANK', 0, FALSE),
('TOK_EMAIL_310', 'ZELLE', DATE '2025-10-20', 'TIER1_BANK', 0, FALSE),
('TOK_PHONE_123', 'ZELLE', DATE '2026-12-12', 'TIER1_BANK', 0, FALSE);

-- ============================================================================
-- 6. Wire transactions (TXW001-TXW020), wire_details, reviews, and claims
-- ============================================================================

INSERT INTO transactions (
    transaction_id, customer_id, amount, product_type, decision, rule_id,
    transaction_date, ip_address, destination, destination_account,
    device_fingerprint, sub_product, channel, currency, is_first_time_beneficiary
) VALUES
('TXW001', 'C015', 42000.00, 'WIRE', 'APPROVED', 'W101', TIMESTAMP '2026-10-05 10:00:00', '192.0.2.15', 'UK_SUPPLIER', 'WACCT_SUP_GB_01', 'DEV015', 'INTL_WIRE', 'ONLINE', 'USD', FALSE),
('TXW002', 'C013', 14000.00, 'WIRE', 'APPROVED', 'W202', TIMESTAMP '2026-10-08 11:30:00', '192.0.2.13', 'DOM_VENDOR_A', 'WACCT_DOM_PAY_02', 'DEV013', 'DOMESTIC_WIRE', 'ONLINE', 'USD', FALSE),
('TXW003', 'C014', 19000.00, 'WIRE', 'APPROVED', 'W303', TIMESTAMP '2026-10-10 14:15:00', '192.0.2.14', 'CPA_TAX_ESCROW', 'WACCT_DOM_TAX_03', 'DEV014', 'DOMESTIC_WIRE', 'BRANCH', 'USD', FALSE),
('TXW004', 'C013', 38500.00, 'WIRE', 'APPROVED', 'W202', TIMESTAMP '2026-10-12 15:45:00', '192.0.2.13', 'SUPPLIER_REDIR', 'WACCT_BEC_MULE_04', 'DEV013', 'DOMESTIC_WIRE', 'ONLINE', 'USD', TRUE),
('TXW005', 'C015', 46000.00, 'WIRE', 'REVIEW', 'W303', TIMESTAMP '2026-10-15 09:20:00', '192.0.2.15', 'DOM_LOGISTICS', 'WACCT_DOM_SUP_05', 'DEV015', 'DOMESTIC_WIRE', 'ONLINE', 'USD', FALSE),
('TXW006', 'C013', 18000.00, 'WIRE', 'APPROVED', 'W101', TIMESTAMP '2026-10-18 13:05:00', '192.0.2.13', 'CA_SUPPLIER', 'WACCT_SUP_CA_06', 'DEV013', 'INTL_WIRE', 'ONLINE', 'USD', FALSE),
('TXW007', 'C015', 62000.00, 'WIRE', 'DECLINED', 'W101', TIMESTAMP '2026-10-20 16:10:00', '192.0.2.15', 'HK_HOLDINGS', 'WACCT_BEC_HK_07', 'DEV015', 'INTL_WIRE', 'ONLINE', 'USD', TRUE),
('TXW008', 'C016', 12500.00, 'WIRE', 'APPROVED', 'W202', TIMESTAMP '2026-11-02 10:30:00', '192.0.2.16', 'METRO_ESCROW', 'WACCT_ESCROW_08', 'DEV016', 'DOMESTIC_WIRE', 'BRANCH', 'USD', FALSE),
('TXW009', 'C016', 85000.00, 'WIRE', 'APPROVED', 'W202', TIMESTAMP '2026-11-06 14:40:00', '192.0.2.16', 'TITLE_CO_ALT', 'WACCT_BEC_TITLE_09', 'DEV016', 'DOMESTIC_WIRE', 'BRANCH', 'USD', TRUE),
('TXW010', 'C015', 52000.00, 'WIRE', 'APPROVED', 'W303', TIMESTAMP '2026-11-09 09:50:00', '192.0.2.15', 'DOM_PARTS_INC', 'WACCT_DOM_SUP_10', 'DEV015', 'DOMESTIC_WIRE', 'ONLINE', 'USD', FALSE),
('TXW011', 'C018', 16000.00, 'WIRE', 'APPROVED', 'W202', TIMESTAMP '2026-11-12 11:20:00', '192.0.2.18', 'FAMILY_TRUST', 'WACCT_FAMILY_11', 'DEV018', 'DOMESTIC_WIRE', 'CALL_CENTER', 'USD', FALSE),
('TXW012', 'C014', 48000.00, 'WIRE', 'APPROVED', 'W303', TIMESTAMP '2026-11-16 15:10:00', '192.0.2.14', 'APAC_TRADING_LTD', 'WACCT_CRYPTO_HK_12', 'DEV014', 'INTL_WIRE', 'ONLINE', 'USD', TRUE),
('TXW013', 'C013', 28000.00, 'WIRE', 'DECLINED', 'W303', TIMESTAMP '2026-11-19 10:15:00', '192.0.2.13', 'DOM_VENDOR_A', 'WACCT_DOM_PAY_02', 'DEV013', 'DOMESTIC_WIRE', 'ONLINE', 'USD', FALSE),
('TXW014', 'C015', 36000.00, 'WIRE', 'APPROVED', 'W101', TIMESTAMP '2026-11-24 12:40:00', '192.0.2.15', 'DE_MACHINERY', 'WACCT_SUP_DE_14', 'DEV015', 'INTL_WIRE', 'ONLINE', 'USD', FALSE),
('TXW015', 'C017', 31000.00, 'WIRE', 'APPROVED', 'W303', TIMESTAMP '2026-12-05 14:30:00', '198.51.100.44', 'MX_SUPPLY_CO', 'WACCT_ATO_MX_15', 'DEV_NEW_017', 'INTL_WIRE', 'ONLINE', 'USD', TRUE),
('TXW016', 'C013', 22000.00, 'WIRE', 'REVIEW', 'W202', TIMESTAMP '2026-12-08 11:00:00', '192.0.2.13', 'DOM_NEW_SUPPLIER', 'WACCT_DOM_VENDOR_16', 'DEV013', 'DOMESTIC_WIRE', 'ONLINE', 'USD', TRUE),
('TXW017', 'C015', 34000.00, 'WIRE', 'REVIEW', 'W303', TIMESTAMP '2026-12-10 09:30:00', '192.0.2.15', 'DOM_LOGISTICS', 'WACCT_DOM_SUP_05', 'DEV015', 'DOMESTIC_WIRE', 'ONLINE', 'USD', FALSE),
('TXW018', 'C018', 29500.00, 'WIRE', 'REVIEW', 'W202', TIMESTAMP '2026-12-11 15:25:00', '192.0.2.18', 'GOLD_ADVISORS', 'WACCT_SCAM_INV_18', 'DEV018', 'DOMESTIC_WIRE', 'CALL_CENTER', 'USD', TRUE),
('TXW019', 'C015', 54000.00, 'WIRE', 'REVIEW', 'W101', TIMESTAMP '2026-12-14 13:45:00', '192.0.2.15', 'SG_PARTNER_LTD', 'WACCT_SUP_SG_19', 'DEV015', 'INTL_WIRE', 'ONLINE', 'USD', TRUE),
('TXW020', 'C014', 11000.00, 'WIRE', 'APPROVED', 'W303', TIMESTAMP '2026-12-18 10:20:00', '192.0.2.14', 'CPA_TAX_ESCROW', 'WACCT_DOM_TAX_03', 'DEV014', 'DOMESTIC_WIRE', 'BRANCH', 'USD', FALSE);

INSERT INTO wire_details (
    transaction_id, wire_direction, wire_scope, beneficiary_name, beneficiary_bank_name,
    beneficiary_country, beneficiary_routing_or_swift, purpose_of_wire, callback_verified,
    callback_outcome, beneficiary_instructions_changed_flag, recall_requested, recall_outcome
) VALUES
('TXW001', 'OUTBOUND', 'INTERNATIONAL', 'Thames Components Ltd', 'Barclays London', 'GB', 'BARCGB22', 'SUPPLIER_INVOICE', TRUE, 'CONFIRMED_LEGIT', FALSE, FALSE, 'NONE'),
('TXW002', 'OUTBOUND', 'DOMESTIC', 'Apex Office Supply LLC', 'First National Bank', 'US', '021000021', 'VENDOR_INVOICE', TRUE, 'CONFIRMED_LEGIT', FALSE, FALSE, 'NONE'),
('TXW003', 'OUTBOUND', 'DOMESTIC', 'Harbor CPA Escrow', 'Commerce Bank', 'US', '026009593', 'TAX_PAYMENT', FALSE, 'NOT_PERFORMED', FALSE, FALSE, 'NONE'),
('TXW004', 'OUTBOUND', 'DOMESTIC', 'Apex Logistics Holding', 'Summit Regional Bank', 'US', '121000358', 'VENDOR_INVOICE', FALSE, 'NOT_PERFORMED', TRUE, TRUE, 'PARTIAL_RECOVERY'),
('TXW005', 'OUTBOUND', 'DOMESTIC', 'Northstar Freight Inc', 'First National Bank', 'US', '021000021', 'SUPPLIER_INVOICE', TRUE, 'CONFIRMED_LEGIT', FALSE, FALSE, 'NONE'),
('TXW006', 'OUTBOUND', 'INTERNATIONAL', 'Maple Packaging Corp', 'RBC Toronto', 'CA', 'ROYCCAT2', 'VENDOR_INVOICE', FALSE, 'NOT_PERFORMED', FALSE, FALSE, 'NONE'),
('TXW007', 'OUTBOUND', 'INTERNATIONAL', 'Victoria Peak Trading', 'Pacific Harbour Bank', 'HK', 'PHBKHKHH', 'VENDOR_INVOICE', TRUE, 'HELD_CANCELLED', TRUE, FALSE, 'NONE'),
('TXW008', 'OUTBOUND', 'DOMESTIC', 'Metro Title & Escrow', 'Commerce Bank', 'US', '026009593', 'REAL_ESTATE_CLOSING', TRUE, 'CONFIRMED_LEGIT', FALSE, FALSE, 'NONE'),
('TXW009', 'OUTBOUND', 'DOMESTIC', 'Metro Title Alt Disbursement', 'Lakeside Regional Bank', 'US', '071000013', 'REAL_ESTATE_CLOSING', TRUE, 'CUSTOMER_INSISTED_OVERRIDE', TRUE, TRUE, 'PARTIAL_RECOVERY'),
('TXW010', 'OUTBOUND', 'DOMESTIC', 'Midwest Precision Parts', 'First National Bank', 'US', '021000021', 'SUPPLIER_INVOICE', FALSE, 'NOT_PERFORMED', FALSE, FALSE, 'NONE'),
('TXW011', 'OUTBOUND', 'DOMESTIC', 'Miller Family Trust', 'Beacon Credit Union', 'US', '211370545', 'FAMILY_SUPPORT', TRUE, 'CONFIRMED_LEGIT', FALSE, FALSE, 'NONE'),
('TXW012', 'OUTBOUND', 'INTERNATIONAL', 'Orient Digital Assets Ltd', 'Harbour Trade Bank', 'HK', 'HTBKHKHH', 'INVESTMENT', FALSE, 'NOT_PERFORMED', FALSE, TRUE, 'NO_RECOVERY'),
('TXW013', 'OUTBOUND', 'DOMESTIC', 'Apex Office Supply LLC', 'First National Bank', 'US', '021000021', 'VENDOR_INVOICE', FALSE, 'NOT_PERFORMED', FALSE, FALSE, 'NONE'),
('TXW014', 'OUTBOUND', 'INTERNATIONAL', 'Rheinland Robotics GmbH', 'Deutsche Handelsbank', 'DE', 'DEUTDEFF', 'SUPPLIER_INVOICE', TRUE, 'CONFIRMED_LEGIT', FALSE, FALSE, 'NONE'),
('TXW015', 'OUTBOUND', 'INTERNATIONAL', 'Sierra Norte Comercio SA', 'Banco del Norte', 'MX', 'BNORMXMM', 'VENDOR_INVOICE', FALSE, 'NOT_PERFORMED', TRUE, TRUE, 'NO_RECOVERY'),
('TXW016', 'OUTBOUND', 'DOMESTIC', 'Keystone Packaging LLC', 'Commerce Bank', 'US', '026009593', 'VENDOR_INVOICE', TRUE, 'CONFIRMED_LEGIT', TRUE, FALSE, 'NONE'),
('TXW017', 'OUTBOUND', 'DOMESTIC', 'Northstar Freight Inc', 'First National Bank', 'US', '021000021', 'SUPPLIER_INVOICE', TRUE, 'CONFIRMED_LEGIT', FALSE, FALSE, 'NONE'),
('TXW018', 'OUTBOUND', 'DOMESTIC', 'Aurum Sovereign Advisors', 'FinTrust Digital Bank', 'US', '031101279', 'INVESTMENT', TRUE, 'HELD_CANCELLED', FALSE, FALSE, 'NONE'),
('TXW019', 'OUTBOUND', 'INTERNATIONAL', 'Merlion Microelectronics', 'DBS Singapore', 'SG', 'DBSSSGSG', 'SUPPLIER_INVOICE', TRUE, 'CONFIRMED_LEGIT', FALSE, FALSE, 'NONE'),
('TXW020', 'OUTBOUND', 'DOMESTIC', 'Harbor CPA Escrow', 'Commerce Bank', 'US', '026009593', 'TAX_PAYMENT', FALSE, 'NOT_PERFORMED', FALSE, FALSE, 'NONE');

INSERT INTO transaction_reviews (transaction_id, final_outcome) VALUES
('TXW001', 'LEGITIMATE'),
('TXW002', 'LEGITIMATE'),
('TXW003', 'LEGITIMATE'),
('TXW004', 'FRAUD'),
('TXW005', 'LEGITIMATE'),
('TXW006', 'LEGITIMATE'),
('TXW007', 'FRAUD'),
('TXW008', 'LEGITIMATE'),
('TXW009', 'FRAUD'),
('TXW010', 'LEGITIMATE'),
('TXW011', 'LEGITIMATE'),
('TXW012', 'FRAUD'),
('TXW013', 'LEGITIMATE'),
('TXW014', 'LEGITIMATE'),
('TXW015', 'FRAUD'),
('TXW016', 'LEGITIMATE'),
('TXW017', 'LEGITIMATE'),
('TXW018', 'FRAUD'),
('TXW019', 'LEGITIMATE'),
('TXW020', 'LEGITIMATE');

-- Note: TXW009 intentionally has 2 claim rows ($50,000 + $35,000; recoveries $15,000 + $10,000)
-- to test one-to-many grain aggregation on Wire claims.
INSERT INTO fraud_claims (
    transaction_id, confirmed_fraud, fraud_loss, claim_type, claim_date, recovery_amount, liability_party
) VALUES
('TXW004', TRUE, 38500.00, 'AUTHORIZED_SCAM_BEC', DATE '2026-10-18', 12000.00, 'CUSTOMER'),
('TXW007', TRUE, 62000.00, 'AUTHORIZED_SCAM_BEC', DATE '2026-10-21', 0.00, 'PREVENTED'),
('TXW009', TRUE, 50000.00, 'AUTHORIZED_SCAM_BEC', DATE '2026-11-10', 15000.00, 'SHARED'),
('TXW009', TRUE, 35000.00, 'AUTHORIZED_SCAM_BEC', DATE '2026-11-10', 10000.00, 'SHARED'),
('TXW012', TRUE, 48000.00, 'AUTHORIZED_SCAM_ROMANCE', DATE '2026-11-28', 0.00, 'CUSTOMER'),
('TXW015', TRUE, 31000.00, 'UNAUTHORIZED_ATO', DATE '2026-12-06', 0.00, 'BANK'),
('TXW018', TRUE, 29500.00, 'AUTHORIZED_SCAM_ROMANCE', DATE '2026-12-12', 0.00, 'PREVENTED');

-- ============================================================================
-- 7. Zelle transactions (TXZ001-TXZ024), zelle_details, reviews, and claims
-- ============================================================================

INSERT INTO transactions (
    transaction_id, customer_id, amount, product_type, decision, rule_id,
    transaction_date, ip_address, destination, destination_account,
    device_fingerprint, sub_product, channel, currency, is_first_time_beneficiary
) VALUES
('TXZ001', 'C019', 140.00, 'ZELLE', 'APPROVED', 'Z101', TIMESTAMP '2026-10-03 10:00:00', '192.0.2.19', 'ZELLE_FAMILY_01', 'TOK_PHONE_101', 'DEV019', 'P2P_STANDARD', 'MOBILE', 'USD', FALSE),
('TXZ002', 'C020', 220.00, 'ZELLE', 'APPROVED', 'Z202', TIMESTAMP '2026-10-06 14:20:00', '192.0.2.20', 'ZELLE_FRIEND_02', 'TOK_EMAIL_102', 'DEV020', 'P2P_STANDARD', 'MOBILE', 'USD', FALSE),
('TXZ003', 'C023', 120.00, 'ZELLE', 'APPROVED', 'Z303', TIMESTAMP '2026-10-09 18:10:00', '192.0.2.23', 'ZELLE_DINNER_03', 'TOK_PHONE_103', 'DEV023', 'P2P_STANDARD', 'MOBILE', 'USD', TRUE),
('TXZ004', 'C019', 1800.00, 'ZELLE', 'APPROVED', 'Z202', TIMESTAMP '2026-10-14 10:15:00', '192.0.2.19', 'FRAUD_SUPPORT_DESK', 'TOK_PHONE_991', 'DEV019', 'P2P_STANDARD', 'MOBILE', 'USD', TRUE),
('TXZ005', 'C019', 1200.00, 'ZELLE', 'APPROVED', 'Z202', TIMESTAMP '2026-10-14 10:26:00', '192.0.2.19', 'FRAUD_SUPPORT_DESK', 'TOK_PHONE_991', 'DEV019', 'P2P_STANDARD', 'MOBILE', 'USD', FALSE),
('TXZ006', 'C024', 750.00, 'ZELLE', 'DECLINED', 'Z303', TIMESTAMP '2026-10-19 12:05:00', '192.0.2.24', 'ROOMMATE_RENT', 'TOK_EMAIL_106', 'DEV024', 'P2P_STANDARD', 'MOBILE', 'USD', TRUE),
('TXZ007', 'C022', 180.00, 'ZELLE', 'APPROVED', 'Z101', TIMESTAMP '2026-10-25 16:40:00', '192.0.2.22', 'ZELLE_SIBLING_07', 'TOK_PHONE_107', 'DEV022', 'P2P_STANDARD', 'MOBILE', 'USD', FALSE),
('TXZ008', 'C020', 350.00, 'ZELLE', 'APPROVED', 'Z202', TIMESTAMP '2026-11-02 11:30:00', '192.0.2.20', 'ZELLE_FRIEND_02', 'TOK_EMAIL_102', 'DEV020', 'P2P_STANDARD', 'MOBILE', 'USD', FALSE),
('TXZ009', 'C020', 2000.00, 'ZELLE', 'APPROVED', 'Z202', TIMESTAMP '2026-11-05 15:10:00', '192.0.2.20', 'BANK_SECURITY_REP', 'TOK_PHONE_991', 'DEV020', 'P2P_STANDARD', 'MOBILE', 'USD', TRUE),
('TXZ010', 'C023', 900.00, 'ZELLE', 'REVIEW', 'Z303', TIMESTAMP '2026-11-08 13:20:00', '192.0.2.23', 'LOCAL_CONTRACTOR', 'TOK_PHONE_110', 'DEV023', 'P2P_STANDARD', 'MOBILE', 'USD', TRUE),
('TXZ011', 'C024', 280.00, 'ZELLE', 'APPROVED', 'Z202', TIMESTAMP '2026-11-11 09:45:00', '192.0.2.24', 'ZELLE_FAMILY_01', 'TOK_PHONE_101', 'DEV024', 'P2P_STANDARD', 'MOBILE', 'USD', FALSE),
('TXZ012', 'C022', 240.00, 'ZELLE', 'APPROVED', 'Z303', TIMESTAMP '2026-11-12 17:15:00', '192.0.2.22', 'NEIGHBOR_HOA', 'TOK_EMAIL_112', 'DEV022', 'P2P_STANDARD', 'MOBILE', 'USD', FALSE),
('TXZ013', 'C021', 1500.00, 'ZELLE', 'APPROVED', 'Z303', TIMESTAMP '2026-11-14 09:18:00', '203.0.113.21', 'FAST_CASHOUT_882', 'TOK_EMAIL_882', 'DEV_NEW_021', 'P2P_STANDARD', 'WEB', 'USD', TRUE),
('TXZ014', 'C021', 1450.00, 'ZELLE', 'DECLINED', 'Z101', TIMESTAMP '2026-11-14 09:24:00', '203.0.113.21', 'FAST_CASHOUT_882', 'TOK_EMAIL_882', 'DEV_NEW_021', 'P2P_STANDARD', 'WEB', 'USD', FALSE),
('TXZ015', 'C019', 600.00, 'ZELLE', 'REVIEW', 'Z303', TIMESTAMP '2026-11-19 14:00:00', '192.0.2.19', 'GRANDCHILD_GIFT', 'TOK_PHONE_115', 'DEV019', 'P2P_STANDARD', 'MOBILE', 'USD', TRUE),
('TXZ016', 'C022', 1500.00, 'ZELLE', 'REVIEW', 'Z202', TIMESTAMP '2026-11-22 11:40:00', '192.0.2.22', 'FRAUD_DEPT_SAFE', 'TOK_PHONE_991', 'DEV022', 'P2P_STANDARD', 'MOBILE', 'USD', TRUE),
('TXZ017', 'C023', 195.00, 'ZELLE', 'APPROVED', 'Z101', TIMESTAMP '2026-12-01 12:30:00', '192.0.2.23', 'ZELLE_DINNER_03', 'TOK_PHONE_103', 'DEV023', 'P2P_STANDARD', 'MOBILE', 'USD', FALSE),
('TXZ018', 'C022', 450.00, 'ZELLE', 'APPROVED', 'Z303', TIMESTAMP '2026-12-03 16:20:00', '192.0.2.22', 'VERIFY_AGENT_882', 'TOK_EMAIL_882', 'DEV022', 'P2P_STANDARD', 'MOBILE', 'USD', TRUE),
('TXZ019', 'C020', 550.00, 'ZELLE', 'REVIEW', 'Z202', TIMESTAMP '2026-12-05 10:50:00', '192.0.2.20', 'CONCERT_TICKETS', 'TOK_EMAIL_119', 'DEV020', 'P2P_STANDARD', 'MOBILE', 'USD', TRUE),
('TXZ020', 'C023', 950.00, 'ZELLE', 'DECLINED', 'Z202', TIMESTAMP '2026-12-06 14:15:00', '192.0.2.23', 'TECH_SUPPORT_PAY', 'TOK_PHONE_120', 'DEV023', 'P2P_STANDARD', 'MOBILE', 'USD', TRUE),
('TXZ021', 'C024', 160.00, 'ZELLE', 'APPROVED', 'Z101', TIMESTAMP '2026-12-08 09:05:00', '192.0.2.24', 'ZELLE_SIBLING_07', 'TOK_PHONE_107', 'DEV024', 'P2P_STANDARD', 'MOBILE', 'USD', FALSE),
('TXZ022', 'C024', 650.00, 'ZELLE', 'APPROVED', 'Z303', TIMESTAMP '2026-12-10 13:00:00', '192.0.2.24', 'MERCHANT_GOODS', 'TOK_EMAIL_310', 'DEV024', 'P2P_STANDARD', 'MOBILE', 'USD', FALSE),
('TXZ023', 'C020', 820.00, 'ZELLE', 'DECLINED', 'Z303', TIMESTAMP '2026-12-12 15:40:00', '192.0.2.20', 'FURNITURE_SELLER', 'TOK_PHONE_123', 'DEV020', 'P2P_STANDARD', 'MOBILE', 'USD', TRUE),
('TXZ024', 'C019', 310.00, 'ZELLE', 'APPROVED', 'Z303', TIMESTAMP '2026-12-15 11:10:00', '192.0.2.19', 'ZELLE_FAMILY_01', 'TOK_PHONE_101', 'DEV019', 'P2P_STANDARD', 'MOBILE', 'USD', FALSE);

INSERT INTO zelle_details (
    transaction_id, sender_enrolled_days, recipient_token, recipient_token_type,
    recipient_token_age_days, recipient_bank_id, is_me_to_me_claim,
    scam_warning_shown, scam_warning_action, active_call_detected
) VALUES
('TXZ001', 620, 'TOK_PHONE_101', 'PHONE', 540, 'FI_TIER1_01', FALSE, FALSE, 'NONE', FALSE),
('TXZ002', 310, 'TOK_EMAIL_102', 'EMAIL', 410, 'FI_TIER1_02', FALSE, FALSE, 'NONE', FALSE),
('TXZ003', 180, 'TOK_PHONE_103', 'PHONE', 50, 'FI_CU_03', FALSE, FALSE, 'NONE', FALSE),
('TXZ004', 631, 'TOK_PHONE_991', 'PHONE', 4, 'FI_FINTECH_09', TRUE, TRUE, 'PROCEEDED_ANYWAY', TRUE),
('TXZ005', 631, 'TOK_PHONE_991', 'PHONE', 4, 'FI_FINTECH_09', TRUE, TRUE, 'PROCEEDED_ANYWAY', TRUE),
('TXZ006', 490, 'TOK_EMAIL_106', 'EMAIL', 210, 'FI_TIER1_01', FALSE, FALSE, 'NONE', FALSE),
('TXZ007', 890, 'TOK_PHONE_107', 'PHONE', 600, 'FI_TIER1_02', FALSE, FALSE, 'NONE', FALSE),
('TXZ008', 337, 'TOK_EMAIL_102', 'EMAIL', 437, 'FI_TIER1_02', FALSE, FALSE, 'NONE', FALSE),
('TXZ009', 340, 'TOK_PHONE_991', 'PHONE', 6, 'FI_FINTECH_09', TRUE, TRUE, 'PROCEEDED_ANYWAY', TRUE),
('TXZ010', 210, 'TOK_PHONE_110', 'PHONE', 120, 'FI_REG_04', FALSE, FALSE, 'NONE', FALSE),
('TXZ011', 512, 'TOK_PHONE_101', 'PHONE', 579, 'FI_TIER1_01', FALSE, FALSE, 'NONE', FALSE),
('TXZ012', 910, 'TOK_EMAIL_112', 'EMAIL', 380, 'FI_CU_03', FALSE, FALSE, 'NONE', FALSE),
('TXZ013', 24, 'TOK_EMAIL_882', 'EMAIL', 2, 'FI_FINTECH_09', FALSE, FALSE, 'NONE', FALSE),
('TXZ014', 24, 'TOK_EMAIL_882', 'EMAIL', 2, 'FI_FINTECH_09', FALSE, FALSE, 'NONE', FALSE),
('TXZ015', 667, 'TOK_PHONE_115', 'PHONE', 190, 'FI_TIER1_01', FALSE, FALSE, 'NONE', FALSE),
('TXZ016', 920, 'TOK_PHONE_991', 'PHONE', 9, 'FI_FINTECH_09', TRUE, TRUE, 'PROCEEDED_ANYWAY', TRUE),
('TXZ017', 233, 'TOK_PHONE_103', 'PHONE', 104, 'FI_CU_03', FALSE, FALSE, 'NONE', FALSE),
('TXZ018', 931, 'TOK_EMAIL_882', 'EMAIL', 6, 'FI_FINTECH_09', TRUE, TRUE, 'PROCEEDED_ANYWAY', TRUE),
('TXZ019', 370, 'TOK_EMAIL_119', 'EMAIL', 11, 'FI_FINTECH_09', FALSE, TRUE, 'PROCEEDED_ANYWAY', FALSE),
('TXZ020', 238, 'TOK_PHONE_120', 'PHONE', 7, 'FI_REG_04', FALSE, TRUE, 'CANCELLED', TRUE),
('TXZ021', 539, 'TOK_PHONE_107', 'PHONE', 636, 'FI_TIER1_02', FALSE, FALSE, 'NONE', FALSE),
('TXZ022', 541, 'TOK_EMAIL_310', 'EMAIL', 410, 'FI_TIER1_01', FALSE, FALSE, 'NONE', FALSE),
('TXZ023', 377, 'TOK_PHONE_123', 'PHONE', 95, 'FI_TIER1_02', FALSE, FALSE, 'NONE', FALSE),
('TXZ024', 693, 'TOK_PHONE_101', 'PHONE', 613, 'FI_TIER1_01', FALSE, FALSE, 'NONE', FALSE);

INSERT INTO transaction_reviews (transaction_id, final_outcome) VALUES
('TXZ001', 'LEGITIMATE'),
('TXZ002', 'LEGITIMATE'),
('TXZ003', 'LEGITIMATE'),
('TXZ004', 'FRAUD'),
('TXZ005', 'FRAUD'),
('TXZ006', 'LEGITIMATE'),
('TXZ007', 'LEGITIMATE'),
('TXZ008', 'LEGITIMATE'),
('TXZ009', 'FRAUD'),
('TXZ010', 'LEGITIMATE'),
('TXZ011', 'LEGITIMATE'),
('TXZ012', 'LEGITIMATE'),
('TXZ013', 'FRAUD'),
('TXZ014', 'FRAUD'),
('TXZ015', 'LEGITIMATE'),
('TXZ016', 'FRAUD'),
('TXZ017', 'LEGITIMATE'),
('TXZ018', 'FRAUD'),
('TXZ019', 'LEGITIMATE'),
('TXZ020', 'LEGITIMATE'),
('TXZ021', 'LEGITIMATE'),
('TXZ022', 'FRAUD'),
('TXZ023', 'LEGITIMATE'),
('TXZ024', 'LEGITIMATE');

INSERT INTO fraud_claims (
    transaction_id, confirmed_fraud, fraud_loss, claim_type, claim_date, recovery_amount, liability_party
) VALUES
('TXZ004', TRUE, 1800.00, 'AUTHORIZED_SCAM_IMPERSONATION', DATE '2026-10-16', 0.00, 'BANK'),
('TXZ005', TRUE, 1200.00, 'AUTHORIZED_SCAM_IMPERSONATION', DATE '2026-10-16', 0.00, 'BANK'),
('TXZ009', TRUE, 2000.00, 'AUTHORIZED_SCAM_IMPERSONATION', DATE '2026-11-08', 400.00, 'BANK'),
('TXZ013', TRUE, 1500.00, 'UNAUTHORIZED_ATO', DATE '2026-11-15', 0.00, 'BANK'),
('TXZ014', TRUE, 1450.00, 'UNAUTHORIZED_ATO', DATE '2026-11-15', 0.00, 'PREVENTED'),
('TXZ016', TRUE, 1500.00, 'AUTHORIZED_SCAM_IMPERSONATION', DATE '2026-11-23', 0.00, 'PREVENTED'),
('TXZ018', TRUE, 450.00, 'AUTHORIZED_SCAM_IMPERSONATION', DATE '2026-12-05', 0.00, 'CUSTOMER'),
('TXZ022', TRUE, 650.00, 'FIRST_PARTY_FRIENDLY', DATE '2026-12-12', 0.00, 'CUSTOMER');

-- ============================================================================
-- 8. Pre-transaction customer events for Wire ATO (C017) & Zelle ATO (C021)
-- ============================================================================

INSERT INTO customer_events (
    customer_id, event_type, event_timestamp, ip_address, device_fingerprint, event_channel, risk_flag
) VALUES
-- Baseline normal logins
('C013', 'LOGIN', TIMESTAMP '2026-10-08 11:20:00', '192.0.2.13', 'DEV013', 'WEB', 'NORMAL'),
('C015', 'LOGIN', TIMESTAMP '2026-10-05 09:50:00', '192.0.2.15', 'DEV015', 'WEB', 'NORMAL'),
('C019', 'LOGIN', TIMESTAMP '2026-10-03 09:55:00', '192.0.2.19', 'DEV019', 'MOBILE', 'NORMAL'),
-- Wire ATO sequence leading to TXW015 (2026-12-05 14:30:00)
('C017', 'LOGIN', TIMESTAMP '2026-12-05 13:52:00', '198.51.100.44', 'DEV_NEW_017', 'WEB', 'NEW_DEVICE'),
('C017', 'PHONE_NUMBER_CHANGED', TIMESTAMP '2026-12-05 14:01:00', '198.51.100.44', 'DEV_NEW_017', 'WEB', 'HIGH_RISK_CHANGE'),
('C017', 'WIRE_LIMIT_INCREASE', TIMESTAMP '2026-12-05 14:10:00', '198.51.100.44', 'DEV_NEW_017', 'WEB', 'HIGH_RISK_CHANGE'),
('C017', 'ADD_WIRE_BENEFICIARY', TIMESTAMP '2026-12-05 14:20:00', '198.51.100.44', 'DEV_NEW_017', 'WEB', 'NEW_BENEFICIARY'),
-- Zelle ATO sequence leading to TXZ013 (09:18:00) & TXZ014 (09:24:00)
('C021', 'LOGIN', TIMESTAMP '2026-11-14 09:00:00', '203.0.113.21', 'DEV_NEW_021', 'WEB', 'NEW_DEVICE'),
('C021', 'PASSWORD_RESET', TIMESTAMP '2026-11-14 09:05:00', '203.0.113.21', 'DEV_NEW_021', 'WEB', 'HIGH_RISK_CHANGE'),
('C021', 'MFA_METHOD_CHANGED', TIMESTAMP '2026-11-14 09:11:00', '203.0.113.21', 'DEV_NEW_021', 'WEB', 'HIGH_RISK_CHANGE');

-- ============================================================================
-- 9. Validation checks: all 10 tables & transaction counts by rail
-- ============================================================================

SELECT 'transactions' AS table_name, COUNT(*) AS row_count FROM transactions
UNION ALL SELECT 'fraud_claims', COUNT(*) FROM fraud_claims
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'transaction_reviews', COUNT(*) FROM transaction_reviews
UNION ALL SELECT 'customer_events', COUNT(*) FROM customer_events
UNION ALL SELECT 'forecast_results', COUNT(*) FROM forecast_results
UNION ALL SELECT 'wire_details', COUNT(*) FROM wire_details
UNION ALL SELECT 'zelle_details', COUNT(*) FROM zelle_details
UNION ALL SELECT 'payee_registry', COUNT(*) FROM payee_registry
UNION ALL SELECT 'rule_metadata', COUNT(*) FROM rule_metadata;

SELECT product_type, COUNT(*) AS tx_count, SUM(amount) AS total_volume
FROM transactions
GROUP BY product_type
ORDER BY product_type;
