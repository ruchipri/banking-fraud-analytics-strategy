# 01 — ACH Fraud Analytics

**Business question:** Where are ACH transaction volume, confirmed fraud, and fraud losses concentrated?

## Analysis plan
1. Aggregate claims to one row per transaction to avoid join fan-out.
2. Filter the ACH population and requested observation window.
3. Report daily transaction count, transaction amount, confirmed fraud count, and confirmed loss.
4. Segment by tenure and transaction amount to identify where risk is concentrated.
5. Explain both count-based and dollar-based exposure.

## Example Snowflake SQL
See [daily ACH portfolio metrics](daily_ach_metrics.sql) and [ACH loss by customer tenure](ach_loss_by_tenure.sql).

## Expected deliverable
A daily or monthly portfolio view with clearly defined denominators, segment comparisons, data-quality checks, and a short business interpretation. Populate findings only after running the query against the synthetic dataset.
