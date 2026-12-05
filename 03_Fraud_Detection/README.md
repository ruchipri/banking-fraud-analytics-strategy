# 03 — Fraud Detection & Account Takeover Patterns

**Business question:** Which event sequences and transaction clusters should be prioritized for investigation?

## Signals to investigate
- New device followed by password reset, new payee, and rapid transfer.
- Multiple customers sharing an IP address or device within a short interval.
- A destination receiving transfers from several unrelated customers.
- Sudden velocity or amount changes relative to a customer's baseline.

## Example SQL
See [ATO event sequence](ato_event_sequence.sql).

These patterns are risk indicators, not definitive fraud labels. Tune thresholds using representative historical data, validate false positives, and apply appropriate privacy and governance controls.
