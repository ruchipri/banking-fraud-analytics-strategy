# Project Log

## Initial foundation
- Created the portfolio structure and documented its intended scope.
- Added a synthetic data dictionary, methodology, and fraud metric denominator guidance.
- Added Snowflake reference SQL for daily ACH metrics, tenure segmentation, rule performance, ATO event sequencing, monthly trends, anomaly detection, and forecast evaluation.

## Databricks migration & live ACH verification
- Created self-contained Databricks SQL setup (`databricks/00_setup_synthetic_data.sql`) and 8 Databricks case-study queries.
- Executed and verified all 8 ACH queries live against a Databricks SQL Serverless warehouse (`workspace.default`), confirming expected row counts and figures.
- Fixed `forecast_month` calculation (`ADD_MONTHS(..., 1)` returning `2027-01-01`) and explicit `INSUFFICIENT_HISTORY` Z-score labeling in both Databricks and Snowflake dialects.
- Aligned `TX020` IP/device with `C008`'s ATO event sequence and aligned `customers.risk_segment` with `tenure_months`.

## Multi-rail Wire & Zelle expansion
- Enhanced core tables (`transactions`, `customers`, `fraud_claims`, `customer_events`) with rail subtypes, origination channels, claim typologies, reporting dates, recall recoveries, and liability party attribution while preserving all ACH benchmarks.
- Added `databricks/01_setup_wire_zelle_data.sql` (idempotent setup for 20 Wire and 24 Zelle transactions plus 4 new tables: `wire_details`, `zelle_details`, `payee_registry`, `rule_metadata`).
- Added real-life practice case briefs (`07_Wire_Fraud_Analytics`, `08_Zelle_Fraud_Analytics`) and 6 starter SQL templates (`databricks/wire_*.sql`, `databricks/zelle_*.sql`) with verified self-check checkpoints.

## Next development steps
- Complete the 6 hands-on Wire & Zelle SQL practice templates in Databricks SQL Editor and verify against the documented checkpoints.
- Document executive policy memos in `06_Business_Case_Studies` / `07_` / `08_` summarizing recommended rule redesigns and controlled rollout guardrails.
- Optionally export and version-control the Databricks AI/BI dashboard (`ACH Fraud Metrics`) extended across ACH, Wire, and Zelle.
