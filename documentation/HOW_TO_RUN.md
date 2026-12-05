# Run This Portfolio — Hiring Manager Quick Start

## Option A: Run in Snowflake (recommended)

1. Create or select a Snowflake database and schema where you are allowed to create tables.
2. Open a Snowflake SQL Worksheet.
3. Open [sql/00_setup_synthetic_data.sql](../sql/00_setup_synthetic_data.sql), copy the entire file into the worksheet, and run it. It creates and loads all fictional sample tables.
4. Confirm the row counts at the bottom of the setup script.
5. Run the individual case-study SQL files:
   - [Daily ACH metrics](../01_ACH_Fraud_Analytics/daily_ach_metrics.sql)
   - [Rule performance](../02_Fraud_Rule_Performance/rule_kpi_template.sql)
   - [ATO sequence](../03_Fraud_Detection/ato_event_sequence.sql)
   - [Monthly trends](../04_Fraud_Trend_Analysis/monthly_loss_trend.sql)
   - [Daily anomaly screen](../04_Fraud_Trend_Analysis/daily_anomaly_detection.sql)
   - [Linear trend forecast](../05_Fraud_Forecasting/monthly_linear_forecast.sql)
   - [Forecast evaluation](../05_Fraud_Forecasting/forecast_evaluation.sql)
6. Compare your results with [expected findings](../documentation/SYNTHETIC_FINDINGS.md).

The setup script uses `CREATE OR REPLACE TABLE`, so rerunning it resets these sample tables. Run it only in a sandbox schema.

## Option B: Run locally

A local SQL engine can be used for exploration, but the project queries are written for Snowflake SQL. Snowflake-specific functions such as `IFF`, `DATEADD`, and `REGR_SLOPE` may need adaptation for another engine. To demonstrate the portfolio faithfully, use Snowflake.

## What a reviewer needs

- A Snowflake account or access to a Snowflake environment with worksheet permissions.
- Permission to create tables in a sandbox database/schema.
- No private banking data, API keys, or employer access is required.

## Data safety

All data is fictional and generated for this portfolio. Never load or share real customer information or proprietary employer data.
