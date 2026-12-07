# Banking Fraud Analytics & Strategy Portfolio

**Databricks SQL | Fraud Detection | Risk Analytics | Forecasting**

An end-to-end banking fraud analytics and strategy portfolio translating operational payments expertise into reproducible Databricks SQL investigations, measurable risk KPIs, and executive policy recommendations across **ACH**, **Wire**, and **Zelle** rails.

> **Data & confidentiality:** All examples use fictional synthetic data. No customer information, employer data, proprietary rule logic, or confidential operational material is included.

## Run the project

**Primary execution environment: Databricks SQL (Free Edition / Serverless SQL Warehouse).** Start with the [Databricks run guide](databricks/README.md).

1. Open Databricks SQL Editor and select a sandbox catalog/schema.
2. Run [Databricks core setup](databricks/00_setup_synthetic_data.sql) for the ACH core tables (36 transactions across 6 tables).
3. Run [Databricks Wire & Zelle setup](databricks/01_setup_wire_zelle_data.sql) in the same schema to populate the 20 Wire + 24 Zelle transactions and 4 rail-detail/reference tables (`wire_details`, `zelle_details`, `payee_registry`, `rule_metadata`).
4. Run any of the **14 case-study SQL queries** linked in [databricks/README.md](databricks/README.md), or import the [Databricks AI/BI dashboard](databricks/ach_fraud_metrics.lvdash.json).
5. Compare outputs with [validated expected findings](documentation/SYNTHETIC_FINDINGS.md).

`00_setup_synthetic_data.sql` uses `CREATE OR REPLACE TABLE` (resetting the 6 core tables), and `01_setup_wire_zelle_data.sql` cleanly replaces the 4 extension tables and resets only Wire/Zelle rows. Use a sandbox schema only.

A Snowflake reference version of the core ACH portfolio is retained in [sql/](sql/).

## Case studies

| Area | Business question | Main analysis |
|---|---|---|
| [01 — ACH fraud analytics](01_ACH_Fraud_Analytics/README.md) | Where are ACH volume, fraud, and losses concentrated? | Daily metrics and tenure segmentation |
| [02 — Fraud rule performance](02_Fraud_Rule_Performance/README.md) | Do controls reduce fraud without unnecessary customer friction? | Capture, approval, and legitimate referral measures |
| [03 — Fraud detection](03_Fraud_Detection/README.md) | Which behavior sequences warrant investigation? | Account-takeover event sequence |
| [04 — Fraud trend analysis](04_Fraud_Trend_Analysis/README.md) | How are fraud losses changing over time? | Monthly trend and daily anomaly screen |
| [05 — Fraud forecasting](05_Fraud_Forecasting/README.md) | What loss level might be expected and how accurate is it? | Linear trend forecast and forecast evaluation |
| [06 — Business case studies](06_Business_Case_Studies/README.md) | What action should a fraud strategy team take? | Cross-rail executive strategy memo & pilot plan |
| [07 — Wire fraud analytics](07_Wire_Fraud_Analytics/README.md) | Where do BEC redirects, callback overrides, and flat thresholds fail on wires? | Gross vs. net recovery, callback risk matrix, pre-wire ATO, rule KPIs |
| [08 — Zelle fraud analytics](08_Zelle_Fraud_Analytics/README.md) | How do impersonator scams, mule token rings, and burst cash-outs bypass warnings? | Claim/liability split, fan-in mule detection, warning friction & velocity |

## Tools and concepts

- **Primary SQL dialect:** Databricks SQL / Spark SQL
- **Reference dialect:** Snowflake SQL
- **Core SQL:** joins, CTEs, `CASE`, `GROUP BY`, conditional aggregation, idempotent setup patterns
- **Analytical SQL:** window functions, `LAG`, rolling averages, self-joins, `TIMESTAMPDIFF` / `DATEDIFF`
- **Fraud measures:** fraud rate, fraud capture rate (count & dollar), approval rate, legitimate share of blocked/referred activity, conventional FPR, net recovery rate
- **Forecasting & visualization:** moving averages, linear regression, MAE, RMSE, MAPE, mean forecast error, historical Z-scores, Databricks AI/BI (Lakeview) dashboarding

## Project documentation

- [Databricks run instructions](databricks/README.md)
- [Hiring manager quick start](documentation/HOW_TO_RUN.md)
- [Synthetic dataset and expected findings](documentation/SYNTHETIC_FINDINGS.md)
- [Forecast evaluation write-up](documentation/forecast_evaluation_results.md)
- [Data dictionary](DATA_DICTIONARY.md)
- [Metric definitions](documentation/METRICS.md)
- [Methodology](documentation/METHODOLOGY.md)
- [Review checklist](documentation/REVIEW_CHECKLIST.md)

## Important metric definitions

- **Fraud rate:** confirmed fraudulent transactions / all eligible transactions.
- **Fraud capture rate:** confirmed fraud detected by a control / all confirmed fraud in the evaluated population.
- **Legitimate share of blocked/referred:** legitimate transactions blocked or referred / all blocked or referred transactions. This is distinct from the conventional statistical false-positive rate (`legitimate flagged / all legitimate`).

Always publish the numerator, denominator, population, and observation window with a percentage.

## Validation status

All setup scripts (10 Unity Catalog tables in `workspace.default`: 80 transactions across ACH, Wire, and Zelle, 22 claim rows, 24 customers, 80 reviews, 15 events, 6 forecast rows, 20 `wire_details`, 24 `zelle_details`, 31 `payee_registry`, 9 `rule_metadata`) and **all 14 Databricks SQL case-study files (19 SQL statements)** have been executed and verified live on a Databricks SQL Serverless warehouse, with outputs matching [SYNTHETIC_FINDINGS.md](documentation/SYNTHETIC_FINDINGS.md).

## Portfolio approach

Define the business question, validate data grain, write transparent SQL, interpret the output, and recommend a measurable, risk-balanced next step. Sample thresholds and results are illustrative, not production policy.
