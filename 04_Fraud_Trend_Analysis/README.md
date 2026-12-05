# 04 — Fraud Trend Analysis

**Business question:** Are fraud counts and losses increasing, decreasing, or shifting across periods?

## Methods
- Daily and monthly aggregations.
- Period-over-period change with LAG.
- Rolling averages to smooth noisy daily values.
- Calendar tables to retain dates with zero activity.
- Segment-level comparisons to distinguish portfolio growth from risk deterioration.

See [monthly loss trend](monthly_loss_trend.sql).
