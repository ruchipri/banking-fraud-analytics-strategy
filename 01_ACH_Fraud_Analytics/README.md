# 01 — ACH Fraud Analytics

**Business question:** Where are ACH transaction volume, confirmed fraud, and fraud losses concentrated?

## Analysis plan
1. Aggregate claims to one row per transaction to avoid join fan-out (`TX003` has two claim rows).
2. Filter the ACH population and requested observation window using explicit half-open timestamp bounds.
3. Report daily transaction count, transaction amount, confirmed fraud count, and confirmed loss.
4. Segment by tenure (`NEW <6 MONTHS` vs. `ESTABLISHED 6+ MONTHS`) and transaction amount to identify where risk is concentrated.
5. Explain both count-based and dollar-based exposure.

## SQL queries
- **Primary (Databricks SQL, verified):** [daily ACH portfolio metrics](../databricks/daily_ach_metrics.sql) and [ACH loss by customer tenure](../databricks/ach_loss_by_tenure.sql)
- **Reference (Snowflake SQL):** [daily_ach_metrics.sql](daily_ach_metrics.sql) and [ach_loss_by_tenure.sql](ach_loss_by_tenure.sql)

## Deliverable & findings
A daily or monthly portfolio view with clearly defined denominators, segment comparisons, data-quality checks, and a short business interpretation. Verified synthetic results are documented in [SYNTHETIC_FINDINGS.md](../documentation/SYNTHETIC_FINDINGS.md) (`12` Nov ACH txs / `$21,350` / `$5,000` loss; `25.00%` fraud rate for `<6 months` vs. `12.50%` for `6+ months`).
