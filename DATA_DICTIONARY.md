# Synthetic Banking Fraud Dataset — Data Dictionary

This is a logical multi-rail schema (ACH, Wire, and Zelle) for educational fraud analytics case studies. It is not a representation of any employer's internal data model. All records are fictional and synthetic.

---

## Core Tables (`databricks/00_setup_synthetic_data.sql` & `sql/00_setup_synthetic_data.sql`)

### `transactions`

| Column | Databricks / Snowflake type | Description |
|---|---|---|
| `transaction_id` | `STRING` / `VARCHAR` | Unique transaction identifier (`TX*` ACH, `TXW*` Wire, `TXZ*` Zelle) |
| `customer_id` | `STRING` / `VARCHAR` | Synthetic customer identifier |
| `amount` | `DECIMAL(18,2)` / `NUMBER(18,2)` | Transaction amount in currency units |
| `product_type` | `STRING` / `VARCHAR` | Payment rail: `ACH`, `WIRE`, or `ZELLE` |
| `decision` | `STRING` / `VARCHAR` | Control outcome: `APPROVED`, `DECLINED`, or `REVIEW` |
| `rule_id` | `STRING` / `VARCHAR` | Primary evaluated rule identifier (`R*`, `W*`, `Z*`); may be NULL |
| `transaction_date` | `TIMESTAMP` / `TIMESTAMP_NTZ` | Transaction event timestamp |
| `ip_address` | `STRING` / `VARCHAR` | Synthetic IP address |
| `destination` | `STRING` / `VARCHAR` | Synthetic destination label |
| `destination_account` | `STRING` / `VARCHAR` | Beneficiary account or Zelle token (`payee_registry.recipient_id`) |
| `device_fingerprint` | `STRING` / `VARCHAR` | Synthetic device token |
| `sub_product` | `STRING` / `VARCHAR` | Rail subtype, e.g. `ACH_DEBIT`, `DOMESTIC_WIRE`, `INTL_WIRE`, `P2P_STANDARD` |
| `channel` | `STRING` / `VARCHAR` | Origination channel: `ONLINE`, `MOBILE`, `WEB`, `BRANCH`, or `CALL_CENTER` |
| `currency` | `STRING` / `VARCHAR` | ISO currency code (e.g., `USD`) |
| `is_first_time_beneficiary` | `BOOLEAN` | `TRUE` if sending to a first-time recipient/beneficiary |

### `customers`

| Column | Databricks / Snowflake type | Description |
|---|---|---|
| `customer_id` | `STRING` / `VARCHAR` | Synthetic customer identifier |
| `tenure_months` | `INT` / `NUMBER` | Customer tenure in months |
| `risk_segment` | `STRING` / `VARCHAR` | Tenure-aligned segment: `NEW` (<6m), `STANDARD` (6–17m), `ESTABLISHED` (18m+) |
| `customer_status` | `STRING` / `VARCHAR` | Illustrative account status (`ACTIVE`) |
| `customer_type` | `STRING` / `VARCHAR` | `CONSUMER`, `SMALL_BUSINESS`, or `COMMERCIAL` |
| `age_band` | `STRING` / `VARCHAR` | `18-34`, `35-54`, `55-64`, `65+`, or `BUSINESS` |
| `avg_monthly_outbound_amount` | `DECIMAL(18,2)` / `NUMBER(18,2)` | Synthetic baseline monthly outbound volume for velocity/amount-ratio checks |

### `fraud_claims`

| Column | Databricks / Snowflake type | Description |
|---|---|---|
| `transaction_id` | `STRING` / `VARCHAR` | Transaction associated with claim |
| `confirmed_fraud` | `BOOLEAN` | Confirmed fraud indicator |
| `fraud_loss` | `DECIMAL(18,2)` / `NUMBER(18,2)` | Gross confirmed fraud exposure (includes prevented attempts when `liability_party = 'PREVENTED'`) |
| `claim_type` | `STRING` / `VARCHAR` | `UNAUTHORIZED_ATO`, `AUTHORIZED_SCAM_BEC`, `AUTHORIZED_SCAM_ROMANCE`, `AUTHORIZED_SCAM_IMPERSONATION`, or `FIRST_PARTY_FRIENDLY` |
| `claim_date` | `DATE` | Date fraud claim was reported (used to compute reporting lag) |
| `recovery_amount` | `DECIMAL(18,2)` / `NUMBER(18,2)` | Funds recovered via recall/interdiction |
| `liability_party` | `STRING` / `VARCHAR` | `PREVENTED` (blocked/held before settlement), `BANK`, `CUSTOMER`, or `SHARED` |

> **Grain warning:** A single transaction may have multiple claim rows (e.g., `TX003` in ACH and `TXW009` in Wire each have two rows). Always aggregate `fraud_claims` to one row per `transaction_id` before joining to `transactions`.
>
> **Loss semantics:** On multi-rail and Wire/Zelle analyses, separate **Prevented exposure** (`liability_party = 'PREVENTED'`) from **Gross realized loss** (`liability_party <> 'PREVENTED'`) and **Net realized loss** (`gross_realized - recovery_amount`). On the baseline ACH portfolio queries (`daily_ach_metrics.sql`, `monthly_loss_trend.sql`), `fraud_claims.fraud_loss` tracks gross confirmed fraud exposure across all evaluated ACH claims for continuity with existing benchmarks.

### `transaction_reviews`

| Column | Databricks / Snowflake type | Description |
|---|---|---|
| `transaction_id` | `STRING` / `VARCHAR` | Reviewed transaction |
| `final_outcome` | `STRING` / `VARCHAR` | `FRAUD` or `LEGITIMATE` |

### `customer_events`

| Column | Databricks / Snowflake type | Description |
|---|---|---|
| `customer_id` | `STRING` / `VARCHAR` | Synthetic customer identifier |
| `event_type` | `STRING` / `VARCHAR` | `LOGIN`, `PASSWORD_RESET`, `ADD_PAYEE`, `PHONE_NUMBER_CHANGED`, `WIRE_LIMIT_INCREASE`, `ADD_WIRE_BENEFICIARY`, `MFA_METHOD_CHANGED` |
| `event_timestamp` | `TIMESTAMP` / `TIMESTAMP_NTZ` | Event timestamp |
| `ip_address` | `STRING` / `VARCHAR` | Synthetic IP address |
| `device_fingerprint` | `STRING` / `VARCHAR` | Synthetic device token |
| `event_channel` | `STRING` / `VARCHAR` | `WEB` or `MOBILE` |
| `risk_flag` | `STRING` / `VARCHAR` | `NORMAL`, `NEW_DEVICE`, `HIGH_RISK_CHANGE`, or `NEW_BENEFICIARY` |

### `forecast_results`

| Column | Databricks / Snowflake type | Description |
|---|---|---|
| `period_start` | `DATE` | Forecasted month or period start |
| `actual_loss` | `DECIMAL(18,2)` / `NUMBER(18,2)` | Observed synthetic fraud loss |
| `forecast_loss` | `DECIMAL(18,2)` / `NUMBER(18,2)` | Forecast value used for evaluation |

---

## Wire & Zelle Extension Tables (`databricks/01_setup_wire_zelle_data.sql`)

### `wire_details`

| Column | Type | Description |
|---|---|---|
| `transaction_id` | `STRING` | Wire transaction identifier (`TXW*`) |
| `wire_direction` | `STRING` | `OUTBOUND` |
| `wire_scope` | `STRING` | `DOMESTIC` or `INTERNATIONAL` |
| `beneficiary_name` | `STRING` | Synthetic beneficiary name |
| `beneficiary_bank_name` | `STRING` | Synthetic receiving bank |
| `beneficiary_country` | `STRING` | ISO-2 country code (`US`, `GB`, `CA`, `DE`, `SG`, `HK`, `MX`) |
| `beneficiary_routing_or_swift` | `STRING` | Synthetic ABA routing or SWIFT BIC |
| `purpose_of_wire` | `STRING` | `SUPPLIER_INVOICE`, `VENDOR_INVOICE`, `TAX_PAYMENT`, `REAL_ESTATE_CLOSING`, `FAMILY_SUPPORT`, `INVESTMENT` |
| `callback_verified` | `BOOLEAN` | Whether an out-of-band callback was attempted/completed |
| `callback_outcome` | `STRING` | `CONFIRMED_LEGIT`, `NOT_PERFORMED`, `CUSTOMER_INSISTED_OVERRIDE`, `HELD_CANCELLED` |
| `beneficiary_instructions_changed_flag` | `BOOLEAN` | `TRUE` if beneficiary account/routing instructions changed vs. prior expectation |
| `recall_requested` | `BOOLEAN` | Whether a Fedwire/SWIFT recall was initiated |
| `recall_outcome` | `STRING` | `NONE`, `PARTIAL_RECOVERY`, `NO_RECOVERY` |

### `zelle_details`

| Column | Type | Description |
|---|---|---|
| `transaction_id` | `STRING` | Zelle transaction identifier (`TXZ*`) |
| `sender_enrolled_days` | `INT` | Days since sender enrolled in Zelle |
| `recipient_token` | `STRING` | Token alias (matches `transactions.destination_account`) |
| `recipient_token_type` | `STRING` | `PHONE` or `EMAIL` |
| `recipient_token_age_days` | `INT` | Age of recipient token on network in days |
| `recipient_bank_id` | `STRING` | Receiving financial institution identifier |
| `is_me_to_me_claim` | `BOOLEAN` | Sender believed they were transferring to their own safe account |
| `scam_warning_shown` | `BOOLEAN` | Whether an in-app scam interstitial warning was displayed |
| `scam_warning_action` | `STRING` | `NONE`, `PROCEEDED_ANYWAY`, `CANCELLED` |
| `active_call_detected` | `BOOLEAN` | Behavioral/device signal indicating an active phone call during send |

### `payee_registry`

| Column | Type | Description |
|---|---|---|
| `recipient_id` | `STRING` | Account or token ID (`transactions.destination_account`) |
| `rail` | `STRING` | `WIRE` or `ZELLE` |
| `first_seen_date` | `DATE` | Date recipient was first observed |
| `external_bank_type` | `STRING` | `TIER1_BANK`, `TIER1_INTL`, `REGIONAL_BANK`, `CREDIT_UNION`, `NEOBANK_FINTECH`, `OFFSHORE_INTL` |
| `prior_fraud_reports_count` | `INT` | Prior consortium/internal fraud reports |
| `is_known_mule_or_watchlist` | `BOOLEAN` | Known mule or watchlist flag |

### `rule_metadata`

| Column | Type | Description |
|---|---|---|
| `rule_id` | `STRING` | Rule identifier (`R101`–`R303`, `W101`–`W303`, `Z101`–`Z303`) |
| `rail` | `STRING` | `ACH`, `WIRE`, or `ZELLE` |
| `rule_name` | `STRING` | Descriptive rule name |
| `rule_action` | `STRING` | `DECLINE`, `REVIEW`, or `REVIEW_OR_DECLINE` |
| `control_type` | `STRING` | `PREVENTIVE`, `DETECTIVE`, `THRESHOLD`, `OPERATIONAL_CALLBACK`, `SCAM_INTERVENTION` |
| `description` | `STRING` | Plain-English control description |

---

## Data-quality expectations

- One row per transaction in `transactions`.
- `fraud_claims` and `transaction_reviews` are deduplicated/aggregated to transaction grain before transaction-level joins.
- Timestamps use a consistent time zone convention; missing values are handled explicitly (`NULLIF`, `COALESCE`).
- Daily/monthly trends account for missing calendar dates when zero-fill is required.
- Forecast training data excludes future information and uses only information available at forecast time.
