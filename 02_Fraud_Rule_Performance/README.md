# 02 — Fraud Rule Performance

**Business question:** Does a control capture confirmed fraud while keeping legitimate customer friction within an acceptable range?

## Evaluation framework
- Fraud capture rate: detected confirmed fraud / all confirmed fraud.
- Approval rate: approved / all eligible transactions.
- False-positive share of blocked: legitimate blocked / all blocked.
- Fraud loss: confirmed dollars attributable to the evaluated population.

Always state how a transaction is classified as detected (for example, blocked or referred by the rule) and use a consistent evaluation window.

## SQL starter
See [rule KPI template](rule_kpi_template.sql). Replace the illustrative column assumptions with the documented synthetic schema before execution.
