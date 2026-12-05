# 04 — Fraud Trend Analysis

**Business question:** Are fraud counts and losses increasing, decreasing, or shifting across periods?

## Methods

- Daily and monthly aggregations.
- Period-over-period change with LAG.
- Rolling averages to smooth noisy daily values.
- Historical-only baselines and Z-scores for anomaly screening.
- Calendar tables where missing dates should count as zero.

## Queries

- [Monthly loss trend](monthly_loss_trend.sql)
- [Daily anomaly detection](daily_anomaly_detection.sql)

Expected monthly loss results and the November anomaly are documented in [synthetic findings](../documentation/SYNTHETIC_FINDINGS.md). An anomaly is an investigation signal, not a fraud label.
