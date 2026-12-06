# 03 — Fraud Detection & Account Takeover Patterns

**Business question:** Which event sequences and transaction clusters should be prioritized for investigation?

## Signals to investigate
- New device followed by password reset, new payee, and rapid transfer.
- Multiple customers sharing an IP address or device (or sending to a shared new mule token) within a short interval.
- A destination receiving transfers from several unrelated customers.
- Sudden velocity or amount changes relative to a customer's baseline.

## SQL queries
- **Primary (Databricks SQL, verified):** [databricks/ato_event_sequence.sql](../databricks/ato_event_sequence.sql) (surfaces `TX020` for customer `C008`)
- **Reference (Snowflake SQL):** [ato_event_sequence.sql](ato_event_sequence.sql)
- **Multi-rail ATO & mule network extensions:** [Wire BEC & ATO](../07_Wire_Fraud_Analytics/README.md) and [Zelle mule ring & velocity detection](../08_Zelle_Fraud_Analytics/README.md)

These patterns are risk indicators, not definitive fraud labels. Tune thresholds using representative historical data, validate false positives, and apply appropriate privacy and governance controls.
