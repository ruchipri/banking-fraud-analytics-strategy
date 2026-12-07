# 07 — Wire Fraud Analytics

**Business question:** Where are outbound wire fraud losses concentrated across domestic and international channels, why are callbacks and static thresholds failing, and what targeted controls reduce net loss without delaying legitimate commercial wires?

---

## Situation & Domain Context

- **Business problem:** In Q4 2026, outbound wire fraud exposure reached **$294,000** across 6 compromised wires (`$698,500` total wire portfolio volume across 20 transactions), while Commercial Relationship Managers reported excessive delays on legitimate supplier wires flagged by the bank's flat `$25,000` wire threshold (`W303`).
- **Irrevocability & recall recovery:** Once settled, Fedwire and SWIFT wires are irrevocable. Analytics must separate **prevented exposure** (`liability_party = 'PREVENTED'`), **gross realized loss**, **recall recovery**, and **net realized loss (`gross_realized - recovered`)**.
- **UCC Article 4A & liability dynamics:** Unauthorized ATO wires (`UNAUTHORIZED_ATO`) create direct **Bank liability**, whereas Business Email Compromise (`AUTHORIZED_SCAM_BEC`) and investment/romance scams (`AUTHORIZED_SCAM_ROMANCE`) typically assign legal liability to the **Customer** or **Shared**, yet still drive operational recall costs, regulatory scrutiny, and relationship attrition.
- **Data grain protection:** Wire `TXW009` contains two claim rows (`$50,000` + `$35,000`; recoveries `$15,000` + `$10,000`). All SQL queries aggregate `fraud_claims` and `transaction_reviews` to one row per `transaction_id` before joining to `transactions` and `wire_details`.

## SQL Queries (Executed & Verified on Databricks SQL Serverless)

- [Wire portfolio exposure & recall recovery](../databricks/wire_portfolio_and_recovery.sql)
- [BEC redirects, callback gaps & pre-wire ATO detection](../databricks/wire_bec_and_callback_gaps.sql)
- [Wire rule effectiveness & alert-fatigue audit](../databricks/wire_rule_performance.sql)

---

## Validated Databricks SQL Results

### 1. Wire Portfolio Exposure & Recall Recovery by Scope

| Wire scope | Wires | Volume | Fraud wires | Prevented | Gross realized | Recovered | Net realized loss | Net recovery rate | Avg reporting lag |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `DOMESTIC` | 13 | $407,500 | 3 | $29,500 | $123,500 | $37,000 | $86,500 | 29.96% | 3.67 days |
| `INTERNATIONAL` | 7 | $291,000 | 3 | $62,000 | $79,000 | $0 | $79,000 | 0.00% | 4.67 days |
| **Total** | **20** | **$698,500** | **6** | **$91,500** | **$202,500** | **$37,000** | **$165,500** | **18.27%** | **4.17 days** |

**Segment concentration & baseline multiples:**
- `CONSUMER` (`35-54`): 1 realized fraud (`TXW009`, `$60,000` net loss), **16.25×** average transaction-to-monthly-baseline ratio.
- `SMALL_BUSINESS` (`BUSINESS`): 2 realized frauds (`TXW004`, `TXW015`, `$57,500` net loss), **2.41×** baseline ratio.
- `CONSUMER` (`65+`): 2 frauds (`TXW018` `$29,500` prevented; `TXW012` `$48,000` net loss), **11.30×** baseline ratio.
- `COMMERCIAL` (`BUSINESS`): 1 fraud (`TXW007`, `$62,000` prevented by `W101`), **1.03×** baseline ratio.

### 2. BEC Redirects, Callback Outcomes & Pre-Wire ATO

| Instructions changed | Callback outcome | Wires | Fraud wires | Fraud rate | Prevented | Gross realized | Recovered | Net realized loss |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| `true` | `CUSTOMER_INSISTED_OVERRIDE` | 1 | 1 | 100.00% | $0 | $85,000 | $25,000 | $60,000 |
| `true` | `NOT_PERFORMED` | 2 | 2 | 100.00% | $0 | $69,500 | $12,000 | $57,500 |
| `true` | `HELD_CANCELLED` | 1 | 1 | 100.00% | $62,000 | $0 | $0 | $0 |
| `true` | `CONFIRMED_LEGIT` | 1 | 0 | 0.00% | $0 | $0 | $0 | $0 |
| `false` | `NOT_PERFORMED` | 6 | 1 | 16.67% | $0 | $48,000 | $0 | $48,000 |
| `false` | `HELD_CANCELLED` | 1 | 1 | 100.00% | $29,500 | $0 | $0 | $0 |
| `false` | `CONFIRMED_LEGIT` | 8 | 0 | 0.00% | $0 | $0 | $0 | $0 |

- **Pre-wire ATO event sequence:** Surfaces **`TXW015`** (`C017`, `$31,000` `INTL_WIRE` to `MX`), executed **38 minutes** after a `NEW_DEVICE` login (`13:52:00`) and preceded by three high-risk changes (`PHONE_NUMBER_CHANGED`, `WIRE_LIMIT_INCREASE`, `ADD_WIRE_BENEFICIARY`) to a watchlist beneficiary.

### 3. Wire Rule Effectiveness & Customer Friction

| Rule ID | Rule name | Evaluated | Fraud | Detected | Legit blk/ref | Approved | Capture rate | Dollar capture | Approval rate | Legit share of blk/ref | Conv. FPR | Net loss |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `W101` | `WIRE_INTL_FIRST_TIME_HIGH_AMT` | 5 | 1 | 1 | 1 | 3 | 100.00% | 100.00% | 60.00% | 50.00% | 25.00% | $0 |
| `W202` | `WIRE_BENEFICIARY_CHANGE_REVIEW` | 7 | 3 | 1 | 1 | 5 | 33.33% | 19.28% | 71.43% | 50.00% | 25.00% | $86,500 |
| `W303` | `WIRE_FLAT_AMOUNT_THRESHOLD_25K` | 8 | 2 | 0 | 3 | 5 | 0.00% | 0.00% | 62.50% | 100.00% | 50.00% | $79,000 |

---

## Key Findings

1. **Changed beneficiary instructions + failed/overridden callbacks drive 71% of net wire losses:** `4` of `5` wires with changed instructions were fraud (`$117,500` net loss on `TXW004`, `TXW009`, `TXW015` when callbacks were skipped or overridden, versus `$62,000` prevented on `TXW007` when held).
2. **International recoveries lag domestic recoveries (`0.00%` vs. `29.96%`):** Both international realized frauds (`TXW012`, `TXW015`) had zero recall recovery alongside a 4.67-day average reporting lag.
3. **Rule `W303` (`$25,000` flat threshold) fails on both precision and recall:** It generated **50.00% conventional FPR** (blocking/referring 3 recurring legitimate supplier wires) while capturing **0.00%** of its 2 fraud cases (`$79,000` net loss).

---

## Executive Recommendations & 30-Day Pilot Guardrails

1. **Prohibit `CUSTOMER_INSISTED_OVERRIDE` on high-risk instruction changes:** Enforce mandatory out-of-band callback verification to a pre-registered number (or a 24-hour cooling-off hold) whenever `beneficiary_instructions_changed_flag = TRUE` on real estate closings or wires `>= $25,000`.
2. **Retire flat `$25k` rule `W303` in favor of context-aware risk triggers:** Exempt established recurring beneficiaries (`is_first_time_beneficiary = FALSE` and `prior_fraud_reports_count = 0`) while triggering hard holds on:
   - First-time `INTERNATIONAL` or `INVESTMENT` wires `>= 5×` the customer's monthly outbound baseline (`TXW012` was `11.30×` baseline for a `65+` customer).
   - Post-profile-change wire velocity (`PHONE_NUMBER_CHANGED` + `WIRE_LIMIT_INCREASE` + `ADD_WIRE_BENEFICIARY` within 60 minutes -> would block `TXW015` pre-settlement).
3. **Controlled rollout & guardrails:** Shadow-test new triggers for 14 days, then pilot for 30 days tracking net wire loss rate, recall rate (`< 24h` SLA), commercial STP approval rate (`>= 85%` on recurring suppliers), and callback queue SLA (`< 2 hours`), with rollback if legitimate commercial wire hold rate exceeds `5%`.

## Limitations
- Synthetic 20-wire sample over one quarter (`Q4 2026`); rule thresholds, baseline multiples, and recovery rates require validation against full historical wire volumes and seasonal closing cycles before production deployment.
