# Project Log

## Initial foundation
- Created the portfolio structure and documented its intended scope.
- Added a synthetic data dictionary, methodology, and fraud metric denominator guidance.
- Designed starter analytical SQL for daily ACH metrics, tenure segmentation, rule performance, ATO event sequencing, monthly trends, anomaly detection, and forecast evaluation.

## Databricks SQL migration & live ACH verification
- Built self-contained Databricks SQL setup (`databricks/00_setup_synthetic_data.sql`) and 8 Databricks case-study queries.
- Executed and verified all 8 ACH queries live against a Databricks SQL Serverless warehouse (`workspace.default`), confirming expected row counts and figures.
- Fixed `forecast_month` calculation (`ADD_MONTHS(..., 1)` returning `2027-01-01`) and added explicit `INSUFFICIENT_HISTORY` Z-score labeling.
- Aligned `TX020` IP/device with `C008`'s ATO event sequence and aligned `customers.risk_segment` with `tenure_months`.

## Multi-rail Wire & Zelle completion & standardization
- Enhanced core tables (`transactions`, `customers`, `fraud_claims`, `customer_events`) with rail subtypes, origination channels, claim typologies, reporting dates, recall recoveries, and liability party attribution while preserving all ACH benchmarks.
- Added `databricks/01_setup_wire_zelle_data.sql` (idempotent setup for 20 Wire and 24 Zelle transactions plus 4 new tables: `wire_details`, `zelle_details`, `payee_registry`, `rule_metadata`).
- Completed and live-verified all 6 Wire & Zelle Databricks SQL analyses (`wire_portfolio_and_recovery.sql`, `wire_bec_and_callback_gaps.sql`, `wire_rule_performance.sql`, `zelle_scam_vs_ato_breakdown.sql`, `zelle_mule_network_detection.sql`, `zelle_friction_and_velocity.sql`) on Databricks SQL Serverless (`workspace.default`).
- Completed executive findings and strategy memos in `06_Business_Case_Studies`, `07_Wire_Fraud_Analytics`, and `08_Zelle_Fraud_Analytics`, and exported the 10-widget AI/BI dashboard (`databricks/ach_fraud_metrics.lvdash.json`).
- Consolidated the entire repository onto a single 100% live-verified Databricks SQL codebase in `databricks/` by removing legacy unexecuted starter scripts.

## Future roadmap
- Add a time-based holdout forecasting backtest with multi-year synthetic seasonality.
- Expand the AI/BI Lakeview dashboard with dedicated Wire recovery and Zelle mule-ring pages.
