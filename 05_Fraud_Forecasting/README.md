# 05 — Fraud Loss Forecasting

**Business question:** What fraud-loss level is plausible for a future period, and how accurate has the method been?

## Methods and queries

1. [Linear trend forecast](monthly_linear_forecast.sql) using Snowflake regression functions.
2. [Forecast evaluation](forecast_evaluation.sql) using MAE, RMSE, MAPE, and mean forecast error.
3. Historical baselines and anomaly screening are covered in [daily anomaly detection](../04_Fraud_Trend_Analysis/daily_anomaly_detection.sql).

The sample includes six illustrative actual/forecast pairs for evaluation. These are pre-populated evaluation examples, not a claim that the regression model was trained on an independent holdout. See [expected findings](../documentation/SYNTHETIC_FINDINGS.md).
