# 08 — Zelle Fraud Analytics

**Business question:** How do bank-impersonation scams, shared mule tokens, and rapid burst cash-outs evade static P2P thresholds and passive warnings, and what dynamic interventions reduce bank-borne net losses while cutting legitimate P2P friction?

---

## Situation & Domain Context

- **Business problem:** In Q4 2026, Zelle fraud escalations surged around "Bank Impersonator / Me-to-Me" social engineering—attackers call customers posing as bank fraud staff, keep them on an active phone call (`active_call_detected = TRUE`), and coach them to bypass in-app warnings while sending funds to freshly registered fintech tokens. Meanwhile, static rule `Z303` (flagging first-time sends `>= $500`) is blocking legitimate rent and contractor payments.
- **Reg E vs. authorized impersonation liability:** Under Regulation E, unauthorized ATOs (`UNAUTHORIZED_ATO`) create mandatory **Bank liability**. Although authorized scams (`AUTHORIZED_SCAM_IMPERSONATION`) have different regulatory rules, bank-impersonation *"me-to-me"* spoofing (`is_me_to_me_claim = TRUE`) resulted in bank-absorbed reimbursements across 3 of 4 realized scam transactions in this portfolio.
- **Mule fan-in & threshold evasion:** Mules aggregate payouts from multiple unrelated victims into sub-14-day neobank tokens (`TOK_PHONE_991`, `TOK_EMAIL_882`), split transfers minutes apart (`TXZ004` + `TXZ005`), and price sends at `$450` (`TXZ018`) to slip under `$500` thresholds.

## SQL Queries (Executed & Verified on Databricks SQL Serverless)

- [Zelle claim typology & Reg E vs. scam liability](../databricks/zelle_scam_vs_ato_breakdown.sql)
- [Zelle fan-in mule network & watchlist detection](../databricks/zelle_mule_network_detection.sql)
- [Zelle warning friction, burst velocity, ATO & rule KPIs](../databricks/zelle_friction_and_velocity.sql)

---

## Validated Databricks SQL Results

### 1. Zelle Claim Typology & Liability Split (24 Transactions, `$17,315` Volume)

| Claim type | Liability party | Claim txs | Me-to-me txs | Prevented | Gross realized | Recovered | Net realized loss | Avg tx amount | Share of net loss |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `AUTHORIZED_SCAM_IMPERSONATION` | `BANK` | 3 | 3 | $0 | $5,000 | $400 | $4,600 | $1,666.67 | 63.89% |
| `UNAUTHORIZED_ATO` | `BANK` | 1 | 0 | $0 | $1,500 | $0 | $1,500 | $1,500.00 | 20.83% |
| `FIRST_PARTY_FRIENDLY` | `CUSTOMER` | 1 | 0 | $0 | $650 | $0 | $650 | $650.00 | 9.03% |
| `AUTHORIZED_SCAM_IMPERSONATION` | `CUSTOMER` | 1 | 1 | $0 | $450 | $0 | $450 | $450.00 | 6.25% |
| `AUTHORIZED_SCAM_IMPERSONATION` | `PREVENTED` | 1 | 1 | $1,500 | $0 | $0 | $0 | $1,500.00 | 0.00% |
| `UNAUTHORIZED_ATO` | `PREVENTED` | 1 | 0 | $1,450 | $0 | $0 | $0 | $1,450.00 | 0.00% |
| **Total (8 confirmed fraud txs)** | — | **8** | **5** | **$2,950** | **$7,600** | **$400** | **$7,200** | **$1,318.75** | **100.00%** |

### 2. Fan-In Mule Token Rings vs. Benign Multi-Sender Tokens

| Recipient token | Type | Bank / FI type | Watchlist | Prior reports | Min token age | Distinct senders | Txs | Fraud txs | Prevented | Net loss | Classification |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---|
| `TOK_PHONE_991` | `PHONE` | `FI_FINTECH_09` (`NEOBANK_FINTECH`) | `true` | 3 | 4d | 3 | 4 | 4 | $1,500 | $4,600 | `MULE_RING_PRIORITY` |
| `TOK_EMAIL_882` | `EMAIL` | `FI_FINTECH_09` (`NEOBANK_FINTECH`) | `true` | 1 | 2d | 2 | 3 | 3 | $1,450 | $1,950 | `MULE_RING_PRIORITY` |
| `TOK_PHONE_101` | `PHONE` | `FI_TIER1_01` (`TIER1_BANK`) | `false` | 0 | 540d | 2 | 3 | 0 | $0 | $0 | `BENIGN_MULTI_SENDER` |
| `TOK_PHONE_107` | `PHONE` | `FI_TIER1_02` (`TIER1_BANK`) | `false` | 0 | 600d | 2 | 2 | 0 | $0 | $0 | `BENIGN_MULTI_SENDER` |

### 3. Scam Warning Effectiveness, Burst Velocity, Pre-Zelle ATO & Rule KPIs

- **Scam warning + active-call coaching matrix:**

| Warning shown | Warning action | Active call | Me-to-me claim | Txs | Fraud txs | Fraud rate | Net realized loss |
|---|---|---|---|---:|---:|---:|---:|
| `true` | `PROCEEDED_ANYWAY` | `true` | `true` | 5 | 5 | 100.00% | $5,050 |
| `true` | `CANCELLED` | `true` | `false` | 1 | 0 | 0.00% | $0 |
| `true` | `PROCEEDED_ANYWAY` | `false` | `false` | 1 | 0 | 0.00% | $0 |
| `false` | `NONE` | `false` | `false` | 17 | 3 | 17.65% | $2,150 |

- **Rapid burst velocity (`<= 15 min` via `LAG()`):** Detects 2 repeat-send bursts: `C019` (`TXZ004 → TXZ005` to `TOK_PHONE_991` in **11 minutes**, `$1,200`) and `C021` (`TXZ013 → TXZ014` to `TOK_EMAIL_882` in **6 minutes**, `$1,450`).
- **Pre-Zelle ATO sequence:** `C021` executed `PASSWORD_RESET` (`09:05`) → `MFA_METHOD_CHANGED` (`09:11`) → `TXZ013` (`09:18`, `$1,500` `APPROVED`) & `TXZ014` (`09:24`, `$1,450` `DECLINED`) within 19 minutes.
- **Zelle rule KPI comparison:**

| Rule ID | Rule name | Evaluated | Fraud | Detected | Legit blk/ref | Approved | Capture rate | Approval rate | Legit share of blk/ref | Conv. FPR | Net loss |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `Z101` | `ZELLE_ATO_MFA_VELOCITY` | 5 | 1 | 1 | 0 | 4 | 100.00% | 80.00% | 0.00% | 0.00% | $0 |
| `Z202` | `ZELLE_NEW_TOKEN_ACTIVE_CALL` | 9 | 4 | 1 | 2 | 6 | 25.00% | 66.67% | 66.67% | 40.00% | $4,600 |
| `Z303` | `ZELLE_FIRST_TIME_OVER_500` | 10 | 3 | 0 | 4 | 6 | 0.00% | 60.00% | 100.00% | 57.14% | $2,600 |

---

## Key Findings

1. **Bank absorbs 84.72% of net Zelle loss (`$6,100` of `$7,200`):** Driven by `$4,600` in bank-impersonation claims and `$1,500` in Reg E unauthorized ATO (`TXZ013`).
2. **Two neobank mule tokens explain 90.97% of net Zelle loss (`$6,550` of `$7,200`):** Both `TOK_PHONE_991` and `TOK_EMAIL_882` combine multi-sender fan-in (`2–3` senders) with `< 10`-day token age and prior fraud reports, contrasting sharply with benign 540–600-day family tokens (`$0` fraud).
3. **Passive warnings fail under live call coaching (`100%` fraud when `PROCEEDED_ANYWAY` + `active_call_detected = TRUE`):** Victims coached by an active caller clicked past the interstitial on all 5 scam attempts (`$5,050` net loss).
4. **Rule `Z303` creates severe P2P friction (`57.14%` FPR) with `0%` capture:** It blocked/referred 4 legitimate sends (rent, contractor, gift, furniture) while missing `$1,500` ATO (`TXZ013`), `$450` under-threshold splitting (`TXZ018`), and `$650` first-party friendly fraud (`TXZ022`).

---

## Executive Recommendations & 30-Day Pilot Guardrails

1. **Replace passive warnings with a mandatory cooling-off hold during active-call coaching:** When `active_call_detected = TRUE` AND (`recipient_token_age_days < 14` OR `is_me_to_me_claim = TRUE`), replace the click-through warning with a 15-minute delay + independent scam-coach callback (`TXZ004`, `TXZ005`, `TXZ009`, `TXZ018` affected).
2. **Deploy real-time mule fan-in & watchlist blocking:** Auto-decline transfers to tokens with `prior_fraud_reports_count >= 1` OR (`distinct_senders >= 2` within 30 days AND `recipient_token_age_days < 14`), preventing `$6,550` in mule losses without touching long-tenured family tokens (`TOK_PHONE_101`, `TOK_PHONE_107`).
3. **Retire `Z303` and route `MFA_METHOD_CHANGED` ATOs to `Z101`:** Extend `Z101` to trigger on `MFA_METHOD_CHANGED` + Zelle within 30 minutes (`TXZ013`) and retire the static `$500` first-time threshold. Exclude `FIRST_PARTY_FRIENDLY` disputes (`TXZ022`) from scam-rule precision/recall metrics and route them to dispute/chargeback policy workflows.
4. **Controlled pilot & guardrails:** Run a 30-day champion/challenger test monitoring bank-borne Zelle net loss bps, legitimate P2P completion rate (`>= 95%`), active-call hold abandonment/rescue rate, and call-center queue wait time (`< 5 min`), with rollback if legitimate P2P completion drops below `92%`.

## Limitations
- Synthetic 24-transaction sample over one quarter (`Q4 2026`); active-call detection telemetry (`active_call_detected`) and consortium token-age feeds require privacy review, mobile OS permission coverage validation, and network SLA testing before production rollout.
