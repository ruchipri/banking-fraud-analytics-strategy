# Run This Portfolio — Hiring Manager Quick Start

## Primary option: Databricks Free Edition

1. Sign in to Databricks and open **SQL Editor**.
2. Select a catalog and sandbox schema where you can create tables.
3. Open [Databricks setup script](../databricks/00_setup_synthetic_data.sql), paste the script into a SQL query, and run it.
4. Confirm the validation output contains 36 transactions, 7 fraud claim rows, 12 customers, 36 reviews, 5 customer events, and 6 forecast rows.
5. Run the eight case-study queries listed in the [Databricks guide](../databricks/README.md).
6. Compare results with [expected synthetic findings](SYNTHETIC_FINDINGS.md).

The setup uses `CREATE OR REPLACE TABLE`, so rerunning it resets the six sample tables. Use a sandbox schema only.

## Alternative: Snowflake

A Snowflake reference version remains available:
- Setup: [sql/00_setup_synthetic_data.sql](../sql/00_setup_synthetic_data.sql)
- Queries: the case-study SQL files in the numbered folders at the repository root.

## What a reviewer needs

- For the primary path: a Databricks Free Edition workspace with SQL Editor access and permission to create tables in a sandbox schema.
- For the alternative path: a Snowflake account or access to a Snowflake environment with worksheet permissions.
- No access to the author's personal workspace, private banking data, API keys, or employer systems is required.

GitHub hosts the source files; it does not execute SQL. A reviewer runs the scripts in their own workspace.

## Validation status

The Databricks scripts are prepared for the platform, but execution in a live workspace is still pending. Confirm the setup row counts and case-study outputs before claiming successful Databricks execution.

## Data safety

All data is fictional and generated for this portfolio. Never load or share real customer information or proprietary employer data.
