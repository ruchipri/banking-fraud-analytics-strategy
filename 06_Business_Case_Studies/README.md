# 06 — Business Case Studies

This section turns analytical output into a decision.

## Findings from the reproducible synthetic dataset

See [Synthetic Dataset — Validated Expected Findings](../documentation/SYNTHETIC_FINDINGS.md) for the complete results and limitations.

Key discussion points:
- November ACH: 12 transactions, $21,350 volume, 2 confirmed fraud transactions, and $5,000 fraud loss.
- Rule R303 has lower capture and approval than the other sample rules, and a higher legitimate share among blocked/referred transactions.
- The ATO event-sequence query identifies TX020 as a candidate for investigation.
- Monthly confirmed losses rise from $3,700 in October to $5,300 in December.
- The sample forecast evaluation has a $200 MAE and +$100 mean forecast error.

## Decision framework

1. **Situation:** business context and decision required.
2. **Evidence:** population, time window, numerator/denominator, and SQL result.
3. **Interpretation:** what changed and which segments or signals explain it.
4. **Options:** potential control changes and expected trade-offs.
5. **Recommendation:** proportionate next action and rationale.
6. **Measurement plan:** success metrics, guardrails, test period, and rollback criteria.
7. **Limitations:** data gaps, label maturity, sample size, and confounding factors.

All results are synthetic and illustrative. They should not be represented as measured outcomes from a real bank.
