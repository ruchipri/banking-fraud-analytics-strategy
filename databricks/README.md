# Run This Portfolio in Databricks

## What you need
- A Databricks workspace (Free Edition or standard workspace).
- Access to **SQL Editor** and a SQL warehouse (Serverless SQL compute works out of the box).
- A sandbox catalog and schema where you can create tables (e.g., `workspace.default` or a dedicated sandbox schema).

## Setup
1. Open your Databricks workspace and go to **SQL Editor** (or connect the Git repo via **Databricks Git folders**).
2. Select your target catalog and sandbox schema.
3. Run [00_setup_synthetic_data.sql](00_setup_synthetic_data.sql). The final validation query returns:
   - `transactions`: 36 (`ACH`)
   - `fraud_claims`: 7
   - `customers`: 12
   - `transaction_reviews`: 36
   - `customer_events`: 5
   - `forecast_results`: 6
4. Run [01_setup_wire_zelle_data.sql](01_setup_wire_zelle_data.sql) in the **same** catalog and schema. Its validation queries confirm all 10 tables and 3 rails:
   - `transactions`: **80** (`ACH`: 36, `WIRE`: 20, `ZELLE`: 24)
   - `fraud_claims`: **22** | `customers`: **24** | `transaction_reviews`: **80** | `customer_events`: **15** | `forecast_results`: **6**
   - `wire_details`: **20** | `zelle_details`: **24** | `payee_registry`: **31** | `rule_metadata`: **9**

## ACH Case Studies (Executed & Verified on Databricks SQL Serverless)
- [Daily ACH metrics](daily_ach_metrics.sql)
- [ACH loss by tenure](ach_loss_by_tenure.sql)
- [Rule performance](rule_kpi_template.sql)
- [ATO event sequence](ato_event_sequence.sql)
- [Monthly loss trend](monthly_loss_trend.sql)
- [Daily anomaly screen](daily_anomaly_detection.sql)
- [Monthly linear forecast](monthly_linear_forecast.sql)
- [Forecast evaluation](forecast_evaluation.sql)

## Wire & Zelle Case Studies (Executed & Verified on Databricks SQL Serverless)
- **Case Study 07 — Wire Fraud Analytics** ([analysis & findings](../07_Wire_Fraud_Analytics/README.md))
  - [Wire portfolio exposure & recall recovery](wire_portfolio_and_recovery.sql)
  - [BEC redirects, callback gaps & pre-wire ATO detection](wire_bec_and_callback_gaps.sql)
  - [Wire rule effectiveness & alert-fatigue audit](wire_rule_performance.sql)
- **Case Study 08 — Zelle Fraud Analytics** ([analysis & findings](../08_Zelle_Fraud_Analytics/README.md))
  - [Zelle claim typology & Reg E vs. scam liability](zelle_scam_vs_ato_breakdown.sql)
  - [Zelle fan-in mule token ring & watchlist detection](zelle_mule_network_detection.sql)
  - [Zelle warning friction, burst velocity, ATO & rule KPIs](zelle_friction_and_velocity.sql)

## AI/BI Dashboard (Lakeview Export)
- [ACH Fraud Metrics dashboard export](ach_fraud_metrics.lvdash.json) — 10-widget Databricks AI/BI dashboard (`ACH Transaction Volume`, `Total Fraud Loss`, `Confirmed Fraud Cases`, `ACH Fraud Rate (%)`, decision mix, monthly loss trend, review outcomes, and rule summaries) targeting `workspace.default`. Import into **Dashboards → Import dashboard from file** in your Databricks workspace.

Compare query outputs with [validated expected findings](../documentation/SYNTHETIC_FINDINGS.md).

## Important
- `00_setup_synthetic_data.sql` uses `CREATE OR REPLACE TABLE` and resets the 6 core tables when rerun.
- `01_setup_wire_zelle_data.sql` is idempotent: it replaces the 4 extension tables and resets only `WIRE`/`ZELLE` rows in shared core tables.
- All records are fictional. Never upload real customer data or proprietary employer information.
- Both setup scripts and all **14 SQL case-study files (19 SQL statements)** have been executed and verified live on a Databricks Serverless SQL warehouse (`workspace.default`).
