# 05 — Fraud Loss Forecasting

**Business question:** What fraud-loss level is plausible for a future period, and how accurate has the method been?

## Methods and queries

1. **Linear trend forecast:** [Databricks SQL (verified)](../databricks/monthly_linear_forecast.sql) | [Snowflake reference](monthly_linear_forecast.sql) — produces `forecast_month = 2027-01-01` and `forecast_loss ≈ $6,266.67` (`slope = $800/month`, `R² ≈ 0.885`).
2. **Forecast evaluation (`MAE`, `RMSE`, `MAPE`, `MFE`):** [Databricks SQL (verified)](../databricks/forecast_evaluation.sql) | [Snowflake reference](forecast_evaluation.sql) | [validated forecast evaluation write-up](../documentation/case_study_08_forecast_evaluation.md).
3. Historical baselines and anomaly screening are covered in [daily anomaly detection](../databricks/daily_anomaly_detection.sql).

The sample includes six illustrative actual/forecast pairs for evaluation (`MAE = $200.00`, `RMSE = $230.94`, `MAPE = 5.25%`, `MFE = +$100.00`). These are pre-populated evaluation examples, not a claim that the regression model was trained on an independent holdout. See [expected findings](../documentation/SYNTHETIC_FINDINGS.md).
