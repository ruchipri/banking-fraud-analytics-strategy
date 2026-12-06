# Run This Portfolio in Databricks Free Edition

## What you need
- A Databricks workspace (Free Edition or standard workspace).
- Access to **SQL Editor** and a SQL warehouse (Serverless SQL compute works out of the box).
- A sandbox catalog and schema where you can create tables (e.g., `workspace.default` or a dedicated sandbox schema).

## Setup
1. Open your Databricks workspace and go to **SQL Editor** (or pull the repository via **Databricks Git folders**).
2. Select your target catalog and sandbox schema.
3. Run [00_setup_synthetic_data.sql](00_setup_synthetic_data.sql). The final validation query returns:
   - `transactions`: 36 (`ACH`)
   - `fraud_claims`: 7
   - `customers`: 12
   - `transaction_reviews`: 36
   - `customer_events`: 5
   - `forecast_results`: 6
4. **To unlock Wire & Zelle practice scenarios**, run [01_setup_wire_zelle_data.sql](01_setup_wire_zelle_data.sql) in the **same** catalog and schema. Its validation queries confirm all 10 tables and 3 rails:
   - `transactions`: **80** (`ACH`: 36, `WIRE`: 20, `ZELLE`: 24)
   - `fraud_claims`: **22** | `customers`: **24** | `transaction_reviews`: **80** | `customer_events`: **15** | `forecast_results`: **6**
   - `wire_details`: **20** | `zelle_details`: **24** | `payee_registry`: **31** | `rule_metadata`: **9**

## Verified ACH Case Studies (Executed on Databricks SQL Serverless)
- [Daily ACH metrics](daily_ach_metrics.sql)
- [ACH loss by tenure](ach_loss_by_tenure.sql)
- [Rule performance](rule_kpi_template.sql)
- [ATO event sequence](ato_event_sequence.sql)
- [Monthly loss trend](monthly_loss_trend.sql)
- [Daily anomaly screen](daily_anomaly_detection.sql)
- [Monthly linear forecast](monthly_linear_forecast.sql)
- [Forecast evaluation](forecast_evaluation.sql)

Compare outputs with [expected findings](../documentation/SYNTHETIC_FINDINGS.md).

## Hands-On Practice Scenarios: Wire & Zelle Fraud
Fill in the `-- TODO:` sections inside these starter SQL templates and validate your numbers against the self-check checkpoints in each case study README:

- **Case Study 07 — Wire Fraud Analytics** ([case brief](../07_Wire_Fraud_Analytics/README.md))
  - [Exercise 7.1 — Wire portfolio & recall recovery](wire_portfolio_and_recovery.sql)
  - [Exercise 7.2 — BEC redirects, callback gaps & pre-wire ATO](wire_bec_and_callback_gaps.sql)
  - [Exercise 7.3 — Wire rule performance & alert-fatigue audit](wire_rule_performance.sql)
- **Case Study 08 — Zelle Fraud Analytics** ([case brief](../08_Zelle_Fraud_Analytics/README.md))
  - [Exercise 8.1 — Zelle claim typology & Reg E vs. scam liability](zelle_scam_vs_ato_breakdown.sql)
  - [Exercise 8.2 — Fan-in mule token ring & watchlist detection](zelle_mule_network_detection.sql)
  - [Exercise 8.3 — Scam warning friction, burst velocity & rule KPIs](zelle_friction_and_velocity.sql)

## Important
- `00_setup_synthetic_data.sql` uses `CREATE OR REPLACE TABLE` and resets the 6 core tables when rerun.
- `01_setup_wire_zelle_data.sql` is idempotent: it replaces the 4 extension tables and resets only `WIRE`/`ZELLE` rows in shared core tables.
- All records are fictional. Never upload real customer data or proprietary employer information.
- The 8 ACH queries above have been executed and verified on a Databricks Serverless Starter Warehouse (`workspace.default`). The enhanced multi-rail setup and 6 Wire/Zelle templates have been validated locally via DuckDB and expression-checked on Databricks, ready for your live SQL Editor practice runs.
