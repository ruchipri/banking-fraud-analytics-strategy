# 04 — Fraud Trend Analysis

**Business question:** Are fraud counts and losses increasing, decreasing, or shifting across periods?

## Methods

- Daily and monthly aggregations.
- Period-over-period change with `LAG`.
- Rolling averages to smooth noisy daily values.
- Historical-only baselines and Z-scores (`INSUFFICIENT_HISTORY` when prior standard deviation is undefined/zero) for anomaly screening.
- Calendar tables where missing dates should count as zero.

## Queries

- **Primary (Databricks SQL, verified):** [Monthly loss trend](../databricks/monthly_loss_trend.sql) and [Daily anomaly detection](../databricks/daily_anomaly_detection.sql)
- **Reference (Snowflake SQL):** [monthly_loss_trend.sql](monthly_loss_trend.sql) and [daily_anomaly_detection.sql](daily_anomaly_detection.sql)

Expected monthly loss results and the November 3 anomaly (`z ≈ 6.72`) are documented in [synthetic findings](../documentation/SYNTHETIC_FINDINGS.md). An anomaly is an investigation signal, not a fraud label.
