# Banking Fraud Analytics & Strategy Portfolio

**SQL | Fraud Detection | Risk Analytics | Forecasting**

A practical portfolio demonstrating how banking fraud operations knowledge can be translated into analytical investigation, measurable risk insights, and business-focused strategy recommendations.

> **Data & confidentiality:** All examples in this repository are educational and use synthetic data or illustrative SQL. No customer information, employer data, proprietary rule logic, or confidential operational material is included. Results shown in examples are not claims about any real bank or portfolio.

## Portfolio objectives

- Analyze ACH transaction activity, confirmed fraud, and fraud-loss trends.
- Evaluate fraud controls using fraud capture, approval, and false-positive measures.
- Identify account-takeover (ATO) and suspicious transaction patterns using customer, device, IP, and destination signals.
- Apply SQL time-series methods to establish baselines, identify anomalies, and forecast fraud losses.
- Convert analytical findings into proportionate, customer-aware mitigation recommendations.

## Case-study roadmap

| Area | Business question | SQL techniques |
|---|---|---|
| [01 — ACH Fraud Analytics](01_ACH_Fraud_Analytics/README.md) | Where are transaction volume, fraud, and losses concentrated? | CTEs, joins, conditional aggregation, segmentation |
| [02 — Fraud Rule Performance](02_Fraud_Rule_Performance/README.md) | Do controls reduce fraud without unnecessary customer friction? | KPI calculations, conditional aggregation, segment analysis |
| [03 — Fraud Detection](03_Fraud_Detection/README.md) | Which combinations of behavior and signals warrant investigation? | Self-joins, time windows, velocity, entity patterns |
| [04 — Fraud Trend Analysis](04_Fraud_Trend_Analysis/README.md) | How are fraud volume and losses changing over time? | Date truncation, LAG, rolling windows |
| [05 — Fraud Forecasting](05_Fraud_Forecasting/README.md) | What loss level might be expected, and how reliable is the forecast? | Moving averages, regression, forecast errors |
| [06 — Business Case Studies](06_Business_Case_Studies/README.md) | What action should a fraud strategy team take based on the evidence? | KPI interpretation, risk/reward trade-offs |

## Tools and concepts

- **SQL dialect:** Snowflake SQL
- **Core SQL:** joins, CTEs, CASE, GROUP BY, conditional aggregation
- **Analytical SQL:** window functions, LAG, rolling averages, self-joins
- **Fraud measures:** fraud rate, fraud capture rate, approval rate, false-positive rate, fraud loss
- **Forecasting:** moving averages, linear regression, MAE, RMSE, MAPE, mean forecast error, Z-scores

## Suggested review path

1. Start with [the data dictionary](DATA_DICTIONARY.md) and [the project methodology](documentation/METHODOLOGY.md).
2. Review the ACH portfolio analysis and rule-performance metrics.
3. Explore the ATO detection patterns.
4. Review trend and forecast methods.
5. Finish with the business case studies and recommendations.

## Important metric definitions

Metric denominators must be stated explicitly. In particular, this portfolio distinguishes:
- **Fraud rate:** confirmed fraudulent transactions / all eligible transactions.
- **Fraud capture rate:** confirmed fraud detected by a control / all confirmed fraud in the evaluated population.
- **False-positive share of blocked transactions:** legitimate transactions blocked / all blocked transactions. This is sometimes called the false discovery proportion; it is not the conventional statistical false-positive rate, whose denominator is all legitimate transactions.

See [metric definitions](documentation/METRICS.md) before comparing results.

## About this portfolio

The goal is to demonstrate an analytical approach: define the business question, validate the data grain, write transparent SQL, interpret the output, and recommend a measurable next step. Any sample thresholds are illustrative starting points, not production policy.

---
**Portfolio status:** Foundation published. Case studies and query examples will be expanded as the project develops.
