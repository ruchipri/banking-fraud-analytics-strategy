-- Forecast evaluation template.
-- Supply one row per forecasted period in FORECAST_RESULTS:
-- period_start, actual_loss, forecast_loss.
SELECT
    AVG(ABS(actual_loss - forecast_loss)) AS mae,
    SQRT(AVG(POWER(actual_loss - forecast_loss, 2))) AS rmse,
    AVG(
        ABS(actual_loss - forecast_loss) * 100.0
        / NULLIF(actual_loss, 0)
    ) AS mape_pct,
    AVG(actual_loss - forecast_loss) AS mean_forecast_error
FROM forecast_results;

-- Interpretation:
-- MAE/RMSE are in currency units.
-- MAPE is undefined for zero actuals; NULLIF excludes those rows.
-- Positive mean forecast error = actuals exceeded forecasts (underforecast).
-- Negative mean forecast error = forecasts exceeded actuals (overforecast).
