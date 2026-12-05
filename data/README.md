# Synthetic Data

The complete fictional dataset is created by [sql/00_setup_synthetic_data.sql](../sql/00_setup_synthetic_data.sql). It creates the required tables and inserts reproducible sample records.

## Quick start

Run the setup script in a Snowflake sandbox schema. It creates 36 transactions, 7 claim rows, 12 customers, 36 review outcomes, 5 customer events, and 6 forecast evaluation rows. The script ends with row-count checks.

See [How to Run This Portfolio](../documentation/HOW_TO_RUN.md) and [expected findings](../documentation/SYNTHETIC_FINDINGS.md).

All identifiers, IP addresses, account tokens, amounts, events, and outcomes are fictional. Never add real customer or employer data.
