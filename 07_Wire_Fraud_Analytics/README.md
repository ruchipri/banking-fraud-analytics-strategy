# 07 — Wire Fraud Analytics (Real-Life Practice Case)

**Scenario:** You are a Senior Fraud Strategy Analyst at a regional bank. In Q4 2026, Finance escalated a sharp jump in outbound wire losses across both commercial/SMB accounts and retail wealth/homebuyer customers, while Commercial Relationship Managers are complaining that the bank's `$25,000` flat wire review threshold (`W303`) is delaying legitimate supplier payments.

**Your mandate:** Diagnose where gross vs. net wire losses are occurring after recall recoveries, pinpoint operational callback and ATO gaps, evaluate the three wire rules (`W101`, `W202`, `W303`), and propose a balanced control redesign.

---

## Domain Context (Banking Wire Fraud)

- **Irrevocability & Recall Recovery:** Unlike card disputes, settled Fedwire / SWIFT wires are irrevocable. Recovery depends on rapid SWIFT/Fedwire recall requests before funds are layered out — making **Prevented** vs. **Gross Realized** vs. **Net Loss (`gross_realized - recovered`)** critical to track separately.
- **Liability under UCC Article 4A:** Unauthorized Account Takeover (`UNAUTHORIZED_ATO`) wires typically create **Bank liability**, whereas Authorized Business Email Compromise (`AUTHORIZED_SCAM_BEC`) or Romance/Investment scams (`AUTHORIZED_SCAM_ROMANCE`) often fall on the **Customer** or **Shared** — though reputational, elder-financial-exploitation, and callback-failure pressure still drives losses and escalations.
- **Data Grain Warning:** Just like `TX003` in ACH, wire `TXW009` has **two rows in `fraud_claims`** (`$50,000` + `$35,000`). Always aggregate `fraud_claims` to one row per `transaction_id` before joining to `transactions` or `wire_details`.

---

## Tables Used

- Core enhanced tables (from [`databricks/00_setup_synthetic_data.sql`](../databricks/00_setup_synthetic_data.sql)): `transactions` (`product_type = 'WIRE'`, `sub_product`, `channel`, `is_first_time_beneficiary`), `customers` (`customer_type`, `age_band`, `avg_monthly_outbound_amount`), `fraud_claims` (`claim_type`, `claim_date`, `recovery_amount`, `liability_party`), `transaction_reviews`, `customer_events`.
- New tables (from [`databricks/01_setup_wire_zelle_data.sql`](../databricks/01_setup_wire_zelle_data.sql)):
  - `wire_details` (wire scope, country, purpose, callback verification & outcome, changed-instructions flag, recall outcome)
  - `payee_registry` (external bank type, prior fraud reports, watchlist status via `transactions.destination_account = payee_registry.recipient_id`)
  - `rule_metadata` (rule names, actions, and control types for `W101`, `W202`, `W303`)

---

## Hands-On SQL Practice Exercises

Open the starter templates in [`databricks/`](../databricks/), write your SQL in Databricks SQL Editor, run them against your sandbox schema, and verify your totals against the self-check checkpoints below.

### Exercise 7.1 — Wire Portfolio Exposure, Gross vs. Net Loss & Recall Recovery
- **Starter template:** [`databricks/wire_portfolio_and_recovery.sql`](../databricks/wire_portfolio_and_recovery.sql)
- **Questions to answer:**
  1. Across the 20 outbound wires (`DOMESTIC` vs. `INTERNATIONAL`), how much exposure was **prevented** (`liability_party = 'PREVENTED'`) vs. **gross realized loss** vs. **recovered** vs. **net realized loss**?
  2. What is the net recovery rate (`recovered / gross_realized`) and average claim reporting lag (`claim_date - transaction_date`) by `wire_scope`?
  3. Which customer segments (`customer_type`, `age_band`) carry the largest realized vs. prevented wire exposure?
- **Self-check checkpoints (Q4 2026, all 20 wires):**
  - Total wires: **20** (**`$698,500`** total volume); Confirmed fraud wires: **6** (`$294,000` total fraud exposure)
  - Prevented (`TXW007`, `TXW018`): **2** wires, **`$91,500`** prevented
  - Gross realized (`TXW004`, `TXW009`, `TXW012`, `TXW015`): **4** wires, **`$202,500`** gross realized (`$37,000` recovered, **`$165,500`** net realized loss, **18.27%** net recovery rate, **4.17 days** avg reporting lag)
  - By scope: **DOMESTIC** = 13 wires (`$407,500`), `$86,500` net loss (`29.96%` recovery); **INTERNATIONAL** = 7 wires (`$291,000`), `$79,000` net loss (`0.00%` recovery)

### Exercise 7.2 — BEC Redirects, Callback Verification Gaps & Pre-Wire ATO Signals
- **Starter template:** [`databricks/wire_bec_and_callback_gaps.sql`](../databricks/wire_bec_and_callback_gaps.sql)
- **Questions to answer:**
  1. Compare fraud rate and realized loss across `(beneficiary_instructions_changed_flag, callback_outcome)`. How much loss occurred when callbacks were `NOT_PERFORMED` vs. `CUSTOMER_INSISTED_OVERRIDE` vs. `HELD_CANCELLED`?
  2. Link `customer_events` (`LOGIN` on `NEW_DEVICE` → high-risk changes such as `PHONE_NUMBER_CHANGED`, `WIRE_LIMIT_INCREASE`, `ADD_WIRE_BENEFICIARY`) to outbound wires within 60 minutes. Which transaction matches a full ATO takeover chain?
- **Self-check checkpoints:**
  - Wires with `beneficiary_instructions_changed_flag = TRUE`: **5** wires (`4` confirmed fraud, `$154,500` gross realized / `$117,500` net realized + `$62,000` prevented)
  - `CUSTOMER_INSISTED_OVERRIDE`: **1** wire (`TXW009`, `$85,000` gross / `$60,000` net)
  - Pre-wire ATO sequence candidate: **1** wire (`TXW015`, customer `C017`, `$31,000`, `INTL_WIRE` to `MX`, 38 minutes after `NEW_DEVICE` login)

### Exercise 7.3 — Wire Rule Effectiveness & Alert-Fatigue Audit
- **Starter template:** [`databricks/wire_rule_performance.sql`](../databricks/wire_rule_performance.sql)
- **Questions to answer:**
  1. Calculate count capture rate, dollar capture rate, approval rate, legitimate share of blocked/referred, and conventional false-positive rate (`legit blocked or referred / all legit`) for `W101`, `W202`, and `W303`.
  2. Why is `W303` failing both Fraud Ops and Commercial Banking?
- **Self-check checkpoints:**
  - `W101`: **5** evaluated, **1** confirmed fraud, **100.00%** capture, **60.00%** approval, **50.00%** legit share of blocked/referred (`25.00%` conventional FPR)
  - `W202`: **7** evaluated, **3** confirmed fraud, **33.33%** count capture (**19.28%** of gross+prevented fraud dollars), **71.43%** approval, **50.00%** legit share of blocked/referred
  - `W303`: **8** evaluated, **2** confirmed fraud (`TXW012` + `TXW015`), **0.00%** capture, **62.50%** approval, **100.00%** legit share of blocked/referred (**50.00%** conventional FPR — 3 of 6 legit wires blocked/referred!)

---

## Strategy & Executive Decision Prompt

After running your queries, prepare a concise 1-page memo answering:
1. **Callback Policy Redesign:** Should `CUSTOMER_INSISTED_OVERRIDE` be prohibited when `beneficiary_instructions_changed_flag = TRUE` on real estate closings or transactions > `$25,000`? What dual-control or cooling-off hold do you recommend?
2. **Replacing `W303`:** How would you replace the blunt `$25,000` threshold (`W303`) using `is_first_time_beneficiary`, `payee_registry` history, `avg_monthly_outbound_amount` ratio, and `wire_scope` (`INTERNATIONAL` vs. `DOMESTIC`) to cut false positives on established recurring suppliers while catching `TXW012` and `TXW015`?
3. **ATO & Senior-Customer Controls:** What pre-wire velocity block should trigger after `PHONE_NUMBER_CHANGED` + `WIRE_LIMIT_INCREASE` (`TXW015`), and what scam intervention fits `65+` customers sending first-time international or investment wires (`TXW012`, `TXW018`)?
4. **Measurement & Guardrails:** What primary KPIs, customer-friction guardrails, and rollback thresholds would you monitor during a 30-day pilot?
