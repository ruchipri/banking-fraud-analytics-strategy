# Fraud Analytics Metric Definitions

Always publish the numerator, denominator, eligible population, and observation window alongside a percentage.

| Metric | Formula | Interpretation |
|---|---|---|
| Fraud rate | Confirmed fraud transactions / eligible transactions | Share of eligible activity confirmed as fraud |
| Fraud capture rate | Fraud transactions detected / all confirmed fraud transactions | Share of confirmed fraud captured by a control |
| Approval rate | Approved transactions / eligible transactions | Share of eligible activity approved |
| False-positive share of blocked | Legitimate blocked transactions / all blocked transactions | Share of blocked activity that was legitimate |
| Conventional false-positive rate | Legitimate transactions incorrectly flagged / all legitimate transactions | Share of legitimate activity incorrectly flagged |
| Average fraud loss | Confirmed fraud loss / confirmed fraud transactions | Average loss per confirmed fraud transaction |
| Loss per transaction | Confirmed fraud loss / eligible transactions | Loss intensity across the evaluated population |

## Evaluation cautions

- A capture rate can rise while customer friction also rises.
- A blocked-transaction legitimate share and conventional false-positive rate are different metrics.
- Compare like-for-like populations and time windows.
- Check for delayed fraud confirmations and claim maturation.
- Use both transaction-weighted and dollar-weighted views when appropriate.
- A pre/post comparison is not proof of causation; consider seasonality, mix shifts, and concurrent changes.
