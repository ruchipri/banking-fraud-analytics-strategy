# 02 — Fraud Rule Performance

**Business question:** Does a control capture confirmed fraud while keeping legitimate customer friction within an acceptable range?

## Evaluation framework
- Fraud capture rate: detected confirmed fraud / all confirmed fraud.
- Approval rate: approved / all eligible transactions.
- Legitimate share of blocked/referred: legitimate blocked or referred / all blocked or referred (distinct from conventional FPR: legitimate blocked or referred / all legitimate).
- Fraud loss: confirmed dollars attributable to the evaluated population.

Always state how a transaction is classified as detected (for example, `DECLINED` or `REVIEW` by the rule) and use a consistent evaluation window.

## SQL queries
- **Primary (Databricks SQL, verified):** [databricks/rule_kpi_template.sql](../databricks/rule_kpi_template.sql)
- **Reference (Snowflake SQL):** [rule_kpi_template.sql](rule_kpi_template.sql)

Verified outputs across `R101`, `R202`, and `R303` are documented in [SYNTHETIC_FINDINGS.md](../documentation/SYNTHETIC_FINDINGS.md).
