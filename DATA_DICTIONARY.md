# Synthetic Banking Fraud Dataset — Data Dictionary

This is a proposed logical schema for educational case studies. It is not a representation of any employer's internal data model. Use generated or manually created synthetic records only.

## transactions

| Column | Suggested type | Description |
|---|---|---|
| transaction_id | VARCHAR | Unique transaction identifier |
| customer_id | VARCHAR | Synthetic customer identifier |
| amount | NUMBER(18,2) | Transaction amount |
| product_type | VARCHAR | Product or rail, e.g. ACH |
| decision | VARCHAR | APPROVED, DECLINED, or REVIEW |
| rule_id | VARCHAR | Illustrative rule identifier; may be NULL |
| transaction_date | TIMESTAMP_NTZ | Transaction event timestamp |
| ip_address | VARCHAR | Synthetic IP value |
| destination | VARCHAR | Synthetic destination label |
| destination_account | VARCHAR | Synthetic destination account token |
| device_fingerprint | VARCHAR | Synthetic device token |

## customers

| Column | Suggested type | Description |
|---|---|---|
| customer_id | VARCHAR | Synthetic customer identifier |
| tenure_months | NUMBER | Customer tenure in months |
| risk_segment | VARCHAR | Illustrative risk segment |
| customer_status | VARCHAR | Illustrative account status |

## fraud_claims

| Column | Suggested type | Description |
|---|---|---|
| transaction_id | VARCHAR | Transaction associated with claim |
| confirmed_fraud | BOOLEAN or NUMBER(1,0) | Confirmed fraud indicator |
| fraud_loss | NUMBER(18,2) | Confirmed loss amount |

**Grain warning:** a transaction may have multiple claim records. Aggregate claims to one row per transaction before joining to transactions, or the join can inflate transaction counts and amounts.

## transaction_reviews

| Column | Suggested type | Description |
|---|---|---|
| transaction_id | VARCHAR | Reviewed transaction |
| final_outcome | VARCHAR | FRAUD or LEGITIMATE |

## customer_events

| Column | Suggested type | Description |
|---|---|---|
| customer_id | VARCHAR | Synthetic customer identifier |
| event_type | VARCHAR | LOGIN, PASSWORD_RESET, ADD_PAYEE, etc. |
| event_timestamp | TIMESTAMP_NTZ | Event time |
| ip_address | VARCHAR | Synthetic IP value |
| device_fingerprint | VARCHAR | Synthetic device token |

## Data-quality expectations

- One row per transaction in the canonical transactions table.
- Confirmed fraud claims are deduplicated or aggregated before transaction-level joins.
- Timestamps use a consistent time zone convention.
- Missing values are handled explicitly.
- A daily or monthly trend includes a complete calendar where missing dates should count as zero.
- Forecast training data excludes future information and uses only information available at forecast time.

## forecast_results

| Column | Suggested type | Description |
|---|---|---|
| period_start | DATE | Forecasted month or period start |
| actual_loss | NUMBER(18,2) | Observed synthetic fraud loss |
| forecast_loss | NUMBER(18,2) | Forecast value used for evaluation |

The setup script loads six illustrative forecast evaluation rows.
