# Portfolio Review Checklist

Use this checklist before sharing a case study with a hiring manager.

- [ ] Business question and decision are explicit.
- [ ] Data source and row grain are documented.
- [ ] One-to-many joins (e.g., `fraud_claims` on `TX003` and `TXW009`) are aggregated before joining to transactions.
- [ ] Date boundaries are inclusive/exclusive and timezone assumptions are stated.
- [ ] Numerators and denominators are visible for all percentages.
- [ ] Nulls, missing dates, insufficient-history baselines, and delayed fraud labels are handled.
- [ ] SQL runs in Databricks SQL (primary) / Snowflake (reference) on the documented synthetic schema.
- [ ] Results are reproducible and clearly labeled synthetic.
- [ ] Prevented exposure, gross realized loss, recall recovery, and net realized loss are separated clearly.
- [ ] Findings are separated from assumptions and hypotheses.
- [ ] Recommendation balances fraud loss, approval, false positives, and customer experience.
- [ ] Limitations and next validation steps are stated.
- [ ] No confidential employer, customer, or proprietary information is present.
