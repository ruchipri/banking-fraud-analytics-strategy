# Fraud-Loss Forecast Evaluation — Validated Results

## Objective
Evaluate forecast accuracy using six supplied actual-versus-forecast observations and interpret the results for fraud-loss planning.

## Validated Databricks SQL results

| Metric | Validated result |
|---|---:|
| Mean Absolute Error (MAE) | $200.00 |
| Root Mean Squared Error (RMSE) | $230.94 |
| Mean Absolute Percentage Error (MAPE) | 5.2528% |
| Mean forecast error (Actual − Forecast) | +$100.00 |

Live Databricks SQL output:
```text
mae       rmse              mape_pct              mean_forecast_error
200.0000  230.9401076758503 5.2528023387844351667 100.000000
```

## Interpretation

- **MAE = $200.00:** The average absolute forecast miss is $200 per observation.
- **RMSE = $230.94:** Larger errors receive greater weight because errors are squared before averaging.
- **MAPE = 5.2528%:** The average absolute error is approximately 5.25% of the actual value for these observations.
- **Mean forecast error = +$100.00:** Using the convention `Actual - Forecast`, a positive result indicates that actual losses exceeded forecasts by $100 on average (consistent underforecasting).

## Recommendation

Do not approve production deployment based only on these metrics. The evaluation contains just six supplied actual/forecast pairs. Validate against a larger, representative historical period, include high-loss periods, inspect forecast bias and outliers, and monitor accuracy over time before relying on the model for financial or fraud-risk planning.

## Important scope note

These six supplied actual/forecast pairs evaluate the provided forecasts. They are **not** an independent holdout backtest of the linear regression model developed in [databricks/monthly_linear_forecast.sql](../databricks/monthly_linear_forecast.sql). MAPE is also undefined when actual values are zero and can be unstable when actual values are close to zero.

## SQL artifact

The executable query is maintained in [databricks/forecast_evaluation.sql](../databricks/forecast_evaluation.sql).

## Validation status

Executed and verified live on Databricks SQL Serverless (`workspace.default`). All four metrics match the expected benchmark values.
