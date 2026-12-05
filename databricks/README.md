# Run This Portfolio in Databricks Free Edition

## What you need
- A Databricks Free Edition workspace.
- Access to the SQL Editor and a SQL warehouse (Free Edition provides serverless SQL compute subject to its quotas).
- A catalog and schema where you can create tables.

## Setup
1. Open your Databricks workspace and go to **SQL Editor**.
2. Select the catalog and schema you want to use (choose a sandbox schema).
3. Open [00_setup_synthetic_data.sql](00_setup_synthetic_data.sql), paste its contents into a SQL query, and run the statements.
4. The final validation query should return these counts:
   - transactions: 36
   - fraud_claims: 7
   - customers: 12
   - transaction_reviews: 36
   - customer_events: 5
   - forecast_results: 6
5. Run the case-study queries in this folder and compare with [expected findings](../documentation/SYNTHETIC_FINDINGS.md).

## Case studies
- [Daily ACH metrics](01_ACH_Fraud_Analytics/daily_ach_metrics.sql)
- [ACH loss by tenure](01_ACH_Fraud_Analytics/ach_loss_by_tenure.sql)
- [Rule performance](02_Fraud_Rule_Performance/rule_kpi_template.sql)
- [ATO event sequence](03_Fraud_Detection/ato_event_sequence.sql)
- [Monthly loss trend](04_Fraud_Trend_Analysis/monthly_loss_trend.sql)
- [Daily anomaly screen](04_Fraud_Trend_Analysis/daily_anomaly_detection.sql)
- [Monthly linear forecast](05_Fraud_Forecasting/monthly_linear_forecast.sql)
- [Forecast evaluation](05_Fraud_Forecasting/forecast_evaluation.sql)

## Important
- The setup uses `CREATE OR REPLACE TABLE` and resets these six sample tables when rerun. Use only a sandbox schema.
- Select the target catalog/schema in the SQL Editor before running setup.
- All records are fictional. Never upload customer data or proprietary employer information.
- Databricks Free Edition has usage and compute limits; this small dataset is designed for lightweight portfolio practice.
- The scripts are prepared for Databricks SQL but have not yet been executed in your workspace. Mark them as tested only after the setup counts and each case-study output have been checked.
