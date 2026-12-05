# 05 — Fraud Loss Forecasting

**Business question:** What fraud-loss level is plausible for a future period, and how accurate has the method been?

## Baselines and models
1. Moving-average baseline.
2. Linear trend using Snowflake regression functions.
3. Holdout evaluation using MAE, RMSE, MAPE, and mean forecast error.
4. Anomaly screening with historical averages and standard deviations.

Forecasts should be compared with a simple baseline and evaluated on periods not used to fit the model. A forecast is a planning estimate, not a fraud decision.

See [forecast evaluation template](forecast_evaluation.sql).
