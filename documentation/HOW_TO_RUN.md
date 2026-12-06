# Run This Portfolio — Hiring Manager Quick Start

## Primary option: Databricks Free Edition

1. Sign in to Databricks and open **SQL Editor** (or connect the Git repo via **Databricks Git folders**).
2. Select a catalog and sandbox schema where you can create tables (e.g., `workspace.default` or a dedicated sandbox schema).
3. Open [Databricks core setup script](../databricks/00_setup_synthetic_data.sql), paste or run the statements, and confirm the validation output returns: `36` transactions, `7` fraud claim rows, `12` customers, `36` reviews, `5` customer events, and `6` forecast rows.
4. *(Optional — Wire & Zelle scenarios)* Run [Databricks Wire & Zelle extension](../databricks/01_setup_wire_zelle_data.sql) in the **same** catalog/schema and confirm: `80` transactions (`36` ACH, `20` WIRE, `24` ZELLE), `22` claim rows, `24` customers, `80` reviews, `15` customer events, `6` forecast rows, `20` `wire_details`, `24` `zelle_details`, `31` `payee_registry`, and `9` `rule_metadata`.
5. Run the 8 verified ACH case-study queries (and/or the 6 Wire & Zelle practice templates) listed in the [Databricks guide](../databricks/README.md).
6. Compare results with [expected synthetic findings](SYNTHETIC_FINDINGS.md).

`00_setup_synthetic_data.sql` uses `CREATE OR REPLACE TABLE` (resetting the 6 core tables), and `01_setup_wire_zelle_data.sql` is idempotent across the 4 extension tables and Wire/Zelle rows. Use a sandbox schema only.

## Alternative: Snowflake (ACH Reference)

A Snowflake reference version of the core ACH portfolio remains available:
- Setup: [sql/00_setup_synthetic_data.sql](../sql/00_setup_synthetic_data.sql) (plus full multi-rail DDL in [sql/00_create_synthetic_schema.sql](../sql/00_create_synthetic_schema.sql))
- Queries: the ACH case-study SQL files in folders `01_` through `05_` at the repository root.

## What a reviewer needs

- For the primary path: a Databricks workspace with SQL Editor access and permission to create tables in a sandbox schema.
- For the alternative path: a Snowflake account with worksheet permissions.
- No access to the author's personal workspace, private banking data, API keys, or employer systems is required.

## Validation status

- **Databricks ACH queries (8 scripts):** Executed and verified live on a Databricks Serverless Starter Warehouse (`workspace.default`), matching [expected synthetic findings](SYNTHETIC_FINDINGS.md).
- **Enhanced schema + Wire & Zelle extension (`01_setup_wire_zelle_data.sql` & 6 practice templates):** Verified locally via DuckDB (including 2x idempotency and all reference checkpoints) plus live Databricks SQL expression checks, and ready to execute in Databricks SQL Editor.

## Data safety

All data is fictional and generated for this portfolio. Never load or share real customer information or proprietary employer data.
