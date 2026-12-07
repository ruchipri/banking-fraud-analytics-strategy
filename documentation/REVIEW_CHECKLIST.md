# Portfolio Review Checklist

All items verified against the live Databricks Serverless workspace (`workspace.default`) and GitHub repository (`main`) prior to hiring-manager review.

- [x] Business question and decision are explicit.
- [x] Data source and row grain are documented.
- [x] One-to-many joins (e.g., `fraud_claims` on `TX003` and `TXW009`) are aggregated before joining to transactions.
- [x] Date boundaries are inclusive/exclusive and timezone assumptions are stated.
- [x] Numerators and denominators are visible for all percentages.
- [x] Nulls, missing dates, insufficient-history baselines, and delayed fraud labels are handled.
- [x] SQL runs in Databricks SQL (primary, 14/14 files verified live) / Snowflake (reference DDL/SQL aligned).
- [x] Results are reproducible and clearly labeled synthetic.
- [x] Prevented exposure, gross realized loss, recall recovery, and net realized loss are separated clearly.
- [x] Findings are separated from assumptions and hypotheses.
- [x] Recommendation balances fraud loss, approval, false positives, and customer experience.
- [x] Limitations and next validation steps are stated.
- [x] No confidential employer, customer, or proprietary information is present.
