# Synthetic Dataset — Validated Expected Findings

**Status:**
- **ACH Core Portfolio (`databricks/`):** Executed and verified live against a Databricks SQL Serverless warehouse (`workspace.default`) across all 8 ACH queries. *(The Snowflake reference scripts in `sql/` and root folders have been reviewed for dialect parity, not executed in a live Snowflake account.)*
- **Wire & Zelle Extension (`databricks/01_setup_wire_zelle_data.sql` + practice cases 07 & 08):** Verified locally via DuckDB DDL/DML execution (including 2x idempotency) and reference queries, with Databricks SQL functions verified on the SQL Serverless warehouse.

---

## Dataset contents

- **Core ACH (`00_setup_synthetic_data.sql`):** 36 ACH transactions across Oct–Dec 2026, 12 customers (`C001`–`C012`), 7 claim rows (6 confirmed fraud txs; `TX003` has 2 rows), 36 reviews, 5 customer events, and 6 forecast evaluation rows.
- **Wire & Zelle Extension (`01_setup_wire_zelle_data.sql`):** Adds 20 Wire (`TXW001`–`TXW020`, `$698,500`) and 24 Zelle (`TXZ001`–`TXZ024`, `$17,315`) transactions, 12 customers (`C013`–`C024`), 15 additional claim rows (7 Wire for 6 fraud wires; 8 Zelle for 8 fraud txs), 44 reviews, 10 pre-wire/Zelle events, 20 `wire_details`, 24 `zelle_details`, 31 `payee_registry` rows, and 9 `rule_metadata` rows.

> **Note on prevented vs. realized loss:** In `fraud_claims`, `fraud_loss` tracks gross confirmed fraud exposure. Use `liability_party = 'PREVENTED'` to separate blocked/held attempts from realized post-settlement losses, and subtract `recovery_amount` for net realized loss. On the core ACH portfolio queries, `fraud_claims.fraud_loss` sums gross confirmed exposure across all ACH claims for consistent baseline reporting.

---

## Case study 1 — November ACH portfolio

| Date | ACH count | Transaction amount | Confirmed fraud | Fraud loss |
|---|---:|---:|---:|---:|
| Nov 1 | 3 | $2,250 | 1 | $800 |
| Nov 2 | 3 | $3,750 | 0 | $0 |
| Nov 3 | 3 | $9,100 | 1 | $4,200 |
| Nov 4 | 3 | $6,250 | 0 | $0 |
| **Total** | **12** | **$21,350** | **2** | **$5,000** |

November fraud rate = 2 / 12 = **16.67%**. The largest daily loss in this sample is November 3 ($4,200). Using only prior observed days, November 3 has a sample Z-score of approximately **6.72** against November 1–2 (and Nov 1–2 return `INSUFFICIENT_HISTORY` because prior sample standard deviation is undefined). `TX003` has two claim rows (`$700 + $500`), so aggregating claims by transaction before joining prevents count/amount inflation.

## Case study 2 — ACH Rule performance

| Rule | Evaluated | Confirmed fraud | Fraud detected | Capture | Approval | Legitimate share of blocked/referred |
|---|---:|---:|---:|---:|---:|---:|
| R101 | 12 | 2 | 2 | 100.00% | 75.00% | 33.33% |
| R202 | 12 | 1 | 1 | 100.00% | 75.00% | 66.67% |
| R303 | 12 | 3 | 2 | 66.67% | 58.33% | 60.00% |

R303 is the weakest performer overall (lowest capture and approval, plus 60% legitimate share among blocked/referred), while R202 has the highest legitimate share of blocked/referred activity (66.67%) despite 100% capture.

## Case study 3 — ACH ATO sequence

Returns **one candidate transfer: `TX020`** (`C008`, `$4,200`, `2026-11-03 11:00:00`), matching `LOGIN → PASSWORD_RESET → ADD_PAYEE → ACH` on `DEV_NEW_008` / `198.51.100.88`.

## Case study 4 — Monthly ACH fraud trend & linear forecast

| Month | Confirmed fraud loss |
|---|---:|
| October 2026 | $3,700 |
| November 2026 | $5,000 |
| December 2026 | $5,300 |

Loss increased $1,300 (+35.14%) Oct→Nov and $300 (+6.00%) Nov→Dec. Linear regression yields `forecast_month = 2027-01-01`, `forecast_loss = $6,266.67` (slope `$800/month`, `R² ≈ 0.885`).

## Case study 5 — Forecast evaluation

- MAE: **$200.00** | RMSE: **$230.94** | MAPE: **5.25%** | Mean forecast error (actual − forecast): **+$100.00**

## Customer-tenure segmentation (all 36 ACH transactions)

| Tenure segment | Transactions | Transaction amount | Confirmed fraud | Fraud loss | Fraud rate |
|---|---:|---:|---:|---:|---:|
| New (<6 months) | 12 | $18,960 | 3 | $7,500 | 25.00% |
| Established (6+ months) | 24 | $42,400 | 3 | $6,500 | 12.50% |

---

## Case study 7 — Wire Fraud Analytics (Verified Checkpoints)

- **Portfolio (`20` wires, `$698,500`):** `6` confirmed fraud wires (`$294,000` gross exposure). `2` prevented (`$91,500`: `TXW007`, `TXW018`); `4` gross realized (`$202,500`), `$37,000` recovered, **`$165,500` net realized loss** (`18.27%` net recovery rate, `4.17` days average reporting lag).
- **By scope:** Domestic = `13` wires (`$407,500`), `$86,500` net loss (`29.96%` recovery); International = `7` wires (`$291,000`), `$79,000` net loss (`0.00%` recovery).
- **Callback & BEC gaps:** `5` wires had `beneficiary_instructions_changed_flag = TRUE` (`4` fraud: `$154,500` gross / `$117,500` net + `$62,000` prevented); `TXW009` (`$85,000` gross / `$60,000` net) had `CUSTOMER_INSISTED_OVERRIDE` and 2 claim rows (`$50,000 + $35,000`). Pre-wire ATO chain surfaces **`TXW015`** (`C017`, `$31,000`, `MX`, `38` minutes after `NEW_DEVICE` login).
- **Wire rule KPIs:**

| Rule | Evaluated | Fraud | Detected | Capture | Dollar Capture | Approval | Legit share of blk/ref | Conv. FPR | Net loss |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| W101 | 5 | 1 | 1 | 100.00% | 100.00% | 60.00% | 50.00% | 25.00% | $0 |
| W202 | 7 | 3 | 1 | 33.33% | 19.28% | 71.43% | 50.00% | 25.00% | $86,500 |
| W303 | 8 | 2 | 0 | 0.00% | 0.00% | 62.50% | 100.00% | 50.00% | $79,000 |

---

## Case study 8 — Zelle Fraud Analytics (Verified Checkpoints)

- **Portfolio (`24` txs, `$17,315`):** `8` confirmed fraud txs (`$10,550` gross exposure). `2` prevented (`$2,950`: `TXZ014`, `TXZ016`); `6` gross realized (`$7,600`), `$400` recovered, **`$7,200` net realized loss**.
- **Claim & liability split:** `BANK` bears **`$6,100` (`84.72%`)** of net realized loss (`$4,600` `AUTHORIZED_SCAM_IMPERSONATION` + `$1,500` `UNAUTHORIZED_ATO`); `CUSTOMER` bears `$1,100` (`$650` `FIRST_PARTY_FRIENDLY` `TXZ022` + `$450` `AUTHORIZED_SCAM_IMPERSONATION` `TXZ018`).
- **Mule token rings vs. family tokens:** `TOK_PHONE_991` (`3` senders, `4` fraud txs, `$4,600` net) and `TOK_EMAIL_882` (`2` senders, `3` fraud txs, `$1,950` net) account for **7 of 8** Zelle fraud txs and **`$6,550 / $7,200` (`90.97%`)** of net realized loss. Benign multi-sender tokens `TOK_PHONE_101` & `TOK_PHONE_107` (`540–600d` age, Tier-1 banks) have `$0` fraud.
- **Friction & velocity:** All `5` `PROCEEDED_ANYWAY` transactions with `active_call_detected = TRUE` were fraud (`$5,050` net loss); `1` user cancelled (`TXZ020`). `LAG()` detects `2` sub-15-minute bursts: `C019` (`TXZ004 → TXZ005`, `11` min) and `C021` (`TXZ013 → TXZ014`, `6` min post-ATO).
- **Zelle rule KPIs:**

| Rule | Evaluated | Fraud | Detected | Capture | Approval | Legit share of blk/ref | Conv. FPR | Net loss |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Z101 | 5 | 1 | 1 | 100.00% | 80.00% | 0.00% | 0.00% | $0 |
| Z202 | 9 | 4 | 1 | 25.00% | 66.67% | 66.67% | 40.00% | $4,600 |
| Z303 | 10 | 3 | 0 | 0.00% | 60.00% | 100.00% | 57.14% | $2,600 |

---

## Reproducibility checks

- After `databricks/00_setup_synthetic_data.sql`: `transactions = 36`, `fraud_claims = 7`, `customers = 12`, `transaction_reviews = 36`, `customer_events = 5`, `forecast_results = 6`.
- After `databricks/01_setup_wire_zelle_data.sql`: `transactions = 80` (`ACH = 36`, `WIRE = 20`, `ZELLE = 24`), `fraud_claims = 22`, `customers = 24`, `transaction_reviews = 80`, `customer_events = 15`, `forecast_results = 6`, `wire_details = 20`, `zelle_details = 24`, `payee_registry = 31`, `rule_metadata = 9`.
