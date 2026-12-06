# 06 — Business Case Studies

This section turns analytical output into a decision.

## Findings from the reproducible synthetic dataset

See [Synthetic Dataset — Validated Expected Findings](../documentation/SYNTHETIC_FINDINGS.md) for the complete results and limitations.

Key ACH discussion points:
- November ACH: 12 transactions, $21,350 volume, 2 confirmed fraud transactions, and $5,000 fraud loss.
- Rule R303 has the lowest capture (`66.67%`) and approval (`58.33%`) among the ACH sample rules alongside an elevated `60.00%` legitimate share among blocked/referred transactions, whereas R202 has the highest legitimate share of blocked/referred activity (`66.67%`) despite `100%` capture.
- The ATO event-sequence query identifies `TX020` as a candidate for investigation.
- Monthly confirmed ACH losses rise from $3,700 in October to $5,300 in December.
- The sample forecast evaluation has a $200 MAE and +$100 mean forecast error.

## Multi-rail strategy scenarios (practice cases)

Apply the decision framework below to the real-life scenarios in:
- [07 — Wire Fraud Analytics](../07_Wire_Fraud_Analytics/README.md) — BEC redirects, callback overrides (`TXW009`), recall recovery, and retiring a blunt `$25,000` wire threshold (`W303`).
- [08 — Zelle Fraud Analytics](../08_Zelle_Fraud_Analytics/README.md) — Bank-impersonator "me-to-me" scams, active-call friction (`PROCEEDED_ANYWAY`), shared mule tokens (`TOK_PHONE_991`, `TOK_EMAIL_882`), and replacing a static `$500` rule (`Z303`).

## Decision framework

1. **Situation:** business context and decision required.
2. **Evidence:** population, time window, numerator/denominator, and SQL result.
3. **Interpretation:** what changed and which segments or signals explain it.
4. **Options:** potential control changes and expected trade-offs.
5. **Recommendation:** proportionate next action and rationale.
6. **Measurement plan:** success metrics, guardrails, test period, and rollback criteria.
7. **Limitations:** data gaps, label maturity, sample size, and confounding factors.

All results are synthetic and illustrative. They should not be represented as measured outcomes from a real bank.
