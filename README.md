# Banking Fraud Analytics & Strategy Portfolio

**Databricks SQL | Fraud Detection | Risk Analytics | Forecasting**

A practical portfolio demonstrating how banking fraud operations knowledge can be translated into analytical investigation, measurable risk insights, and business-focused strategy recommendations.

> **Data & confidentiality:** All examples use fictional synthetic data. No customer information, employer data, proprietary rule logic, or confidential operational material is included.

## Run the project

**Primary execution environment: Databricks Free Edition.** Start with the [Databricks run guide](databricks/README.md).

1. Open Databricks SQL Editor and select a sandbox catalog/schema.
2. Run [Databricks synthetic-data setup](databricks/00_setup_synthetic_data.sql).
3. Run the Databricks case-study SQL files linked in [databricks/README.md](databricks/README.md).
4. Compare outputs with [synthetic expected findings](documentation/SYNTHETIC_FINDINGS.md).

The setup script uses `CREATE OR REPLACE TABLE`; rerunning it resets the six sample tables. Use a sandbox schema only.

A Snowflake reference version is retained in [sql/](sql/).

## Case studies

| Area | Business question | Main analysis |
|---|---|---|
| ACH fraud analytics | Where are ACH volume, fraud, and losses concentrated? | Daily metrics and tenure segmentation |
| Fraud rule performance | Do controls reduce fraud without unnecessary customer friction? | Capture, approval, and legitimate referral measures |
| Fraud detection | Which behavior sequences warrant investigation? | Account-takeover event sequence |
| Fraud trend analysis | How are fraud losses changing over time? | Monthly trend and daily anomaly screen |
| Fraud forecasting | What loss level might be expected and how accurate is it? | Linear trend forecast and forecast evaluation |
| Business case studies | What action should a fraud strategy team take? | Findings and recommendations |

## Tools and concepts

- **Primary SQL dialect:** Databricks SQL / Spark SQL
- **Reference dialect:** Snowflake SQL
- **Core SQL:** joins, CTEs, CASE, GROUP BY, conditional aggregation
- **Analytical SQL:** window functions, LAG, rolling averages, self-joins
- **Fraud measures:** fraud rate, fraud capture rate, approval rate, legitimate share of blocked/referred activity
- **Forecasting:** moving averages, regression, MAE, RMSE, MAPE, mean forecast error, Z-scores

## Project documentation

- [Databricks run instructions](databricks/README.md)
- [Hiring manager quick start](documentation/HOW_TO_RUN.md)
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

The synthetic records and expected findings have been independently recalculated. Databricks SQL scripts have been added, but **have not yet been executed in the user's Databricks workspace**. Do not describe them as Databricks-tested until the setup row counts and case-study outputs have been confirmed there.

## Portfolio approach

Define the business question, validate data grain, write transparent SQL, interpret the output, and recommend a measurable next step. Sample thresholds and results are illustrative, not production policy.
