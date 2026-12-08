# Run This Portfolio — Hiring Manager Quick Start

## Execution Environment: Databricks SQL (Free Edition / Serverless SQL Warehouse)

1. Sign in to Databricks and open **SQL Editor** (or connect the repository via **Databricks Git folders**).
2. Select a catalog and sandbox schema where you can create tables (e.g., `workspace.default` or a dedicated sandbox schema).
3. Run [Databricks core setup](../databricks/00_setup_synthetic_data.sql) and confirm the validation output returns: `36` transactions, `7` fraud claim rows, `12` customers, `36` reviews, `5` customer events, and `6` forecast rows.
4. Run [Databricks Wire & Zelle setup](../databricks/01_setup_wire_zelle_data.sql) in the **same** catalog/schema and confirm: `80` transactions (`36` ACH, `20` WIRE, `24` ZELLE), `22` claim rows, `24` customers, `80` reviews, `15` customer events, `6` forecast rows, `20` `wire_details`, `24` `zelle_details`, `31` `payee_registry`, and `9` `rule_metadata`.
5. Run any of the **14 verified case-study queries** listed in the [Databricks guide](../databricks/README.md) (8 ACH + 6 Wire/Zelle).
6. *(Optional)* Import the [ACH Fraud Metrics AI/BI dashboard](../databricks/ach_fraud_metrics.lvdash.json) via **Dashboards → Import dashboard from file** to inspect the visual metrics layer.
7. Compare query outputs with [validated expected findings](SYNTHETIC_FINDINGS.md).

`00_setup_synthetic_data.sql` uses `CREATE OR REPLACE TABLE` (resetting the 6 core tables), and `01_setup_wire_zelle_data.sql` is idempotent across the 4 extension tables and Wire/Zelle rows. Use a sandbox schema only.

## What a reviewer needs

- A Databricks workspace with SQL Editor access and permission to create tables in a sandbox schema.
- No access to the author's personal workspace, private banking data, API keys, or employer systems is required.

## Validation status

Both setup scripts (all 10 tables in `workspace.default`) and **all 14 Databricks SQL case-study files (19 statements)** have been executed and verified live on a Databricks Serverless SQL warehouse, matching [validated expected findings](SYNTHETIC_FINDINGS.md).

## Data safety

All data is fictional and generated for this portfolio. Never load or share real customer information or proprietary employer data.
