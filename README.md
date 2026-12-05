# Banking Fraud Analytics & Strategy Portfolio

**SQL | Fraud Detection | Risk Analytics | Forecasting**

A practical portfolio demonstrating how banking fraud operations knowledge can be translated into analytical investigation, measurable risk insights, and business-focused strategy recommendations.

> **Data & confidentiality:** All examples use fictional synthetic data. No customer information, employer data, proprietary rule logic, or confidential operational material is included.

## Run the project

**Hiring managers: start here:** [How to Run This Portfolio](documentation/HOW_TO_RUN.md).

1. Open a Snowflake SQL Worksheet.
2. Run [sql/00_setup_synthetic_data.sql](sql/00_setup_synthetic_data.sql) to create and load all sample tables.
3. Run the case-study SQL files listed below.
4. Compare the output with [synthetic expected findings](documentation/SYNTHETIC_FINDINGS.md).

The setup script is rerunnable and uses CREATE OR REPLACE TABLE; use a sandbox schema because rerunning it resets the sample tables.

## Case studies

| Area | Business question | Main SQL |
|---|---|---|
| [01 — ACH Fraud Analytics](01_ACH_Fraud_Analytics/README.md) | Where are ACH volume, fraud, and losses concentrated? | [Daily ACH metrics](01_ACH_Fraud_Analytics/daily_ach_metrics.sql) · [Tenure segmentation](01_ACH_Fraud_Analytics/ach_loss_by_tenure.sql) |
| [02 — Fraud Rule Performance](02_Fraud_Rule_Performance/README.md) | Do controls reduce fraud without unnecessary customer friction? | [Rule KPI analysis](02_Fraud_Rule_Performance/rule_kpi_template.sql) |
| [03 — Fraud Detection](03_Fraud_Detection/README.md) | Which behavior sequences warrant investigation? | [ATO event sequence](03_Fraud_Detection/ato_event_sequence.sql) |
| [04 — Fraud Trend Analysis](04_Fraud_Trend_Analysis/README.md) | How are fraud losses changing over time? | [Monthly trend](04_Fraud_Trend_Analysis/monthly_loss_trend.sql) · [Daily anomaly screen](04_Fraud_Trend_Analysis/daily_anomaly_detection.sql) |
| [05 — Fraud Forecasting](05_Fraud_Forecasting/README.md) | What loss level might be expected and how accurate is it? | [Linear trend forecast](05_Fraud_Forecasting/monthly_linear_forecast.sql) · [Forecast evaluation](05_Fraud_Forecasting/forecast_evaluation.sql) |
| [06 — Business Case Studies](06_Business_Case_Studies/README.md) | What action should a fraud strategy team take? | [Findings and recommendations](documentation/SYNTHETIC_FINDINGS.md) |

## Tools and concepts

- **SQL dialect:** Snowflake SQL
- **Core SQL:** joins, CTEs, CASE, GROUP BY, conditional aggregation
- **Analytical SQL:** window functions, LAG, rolling averages, self-joins
- **Fraud measures:** fraud rate, fraud capture rate, approval rate, legitimate share of blocked/referred activity
- **Forecasting:** moving averages, regression, MAE, RMSE, MAPE, mean forecast error, Z-scores

## Project documentation

- [How to run the portfolio](documentation/HOW_TO_RUN.md)
- [Synthetic dataset and expected findings](documentation/SYNTHETIC_FINDINGS.md)
- [Data dictionary](DATA_DICTIONARY.md)
- [Metric definitions](documentation/METRICS.md)
- [Methodology](documentation/METHODOLOGY.md)
- [Review checklist](documentation/REVIEW_CHECKLIST.md)

## Important metric definitions

- **Fraud rate:** confirmed fraudulent transactions / all eligible transactions.
- **Fraud capture rate:** confirmed fraud detected by a control / all confirmed fraud in the evaluated population.
- **Legitimate share of blocked/referred:** legitimate transactions blocked or referred / all blocked or referred transactions. This is not the conventional statistical false-positive rate.

Always publish the numerator, denominator, population, and observation window with a percentage.

## Validation status

The sample records and expected outputs have been independently recalculated and checked for consistency. SQL has been reviewed against the documented Snowflake schema, but **has not yet been executed in a live Snowflake account**. Do not describe it as Snowflake-executed until that final environment test is completed.

## Portfolio approach

Define the business question, validate data grain, write transparent SQL, interpret the output, and recommend a measurable next step. Sample thresholds and results are illustrative, not production policy.
