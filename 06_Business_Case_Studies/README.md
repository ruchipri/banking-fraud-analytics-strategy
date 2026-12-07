# 06 — Business Case Studies & Executive Strategy Memo

This section synthesizes the cross-rail SQL findings (**ACH**, **Wire**, and **Zelle**) into prioritized fraud strategy decisions, trade-offs, and controlled rollout plans.

---

## Executive Memo: Q4 Cross-Rail Fraud Control Redesign

**To:** Head of Fraud Risk & Payment Operations  
**Scope:** Outbound ACH (36 txs / $61,360), Outbound Wire (20 txs / $698,500), and Zelle P2P (24 txs / $17,315) across Q4 2026 (synthetic portfolio dataset)  
**Net Realized Exposure Identified:** **$181,000** across realized losses (ACH `$8,500` bank-borne / `$14,000` gross, Wire `$165,500` net after `$37,000` recovery, Zelle `$7,200` net).

### 1. Cross-Rail Diagnosis (Where Current Controls Fail)

| Rail | Primary vulnerability | Underperforming rule | Quantified failure |
|---|---|---|---|
| **ACH** | Early-tenure ATO (`25.00%` fraud rate `<6 mo` vs. `12.50%` `6+ mo`) + post-reset transfers (`TX020`) | `R303` (static screen) | Lowest capture (`66.67%`) & approval (`58.33%`), plus `60.00%` legit share of blocked/referred |
| **Wire** | Changed-instruction BEC redirects + `CUSTOMER_INSISTED_OVERRIDE` (`$117,500` net loss) + pre-wire ATO (`TXW015`) | `W303` (flat `$25k` rule) | **0.00% capture** on 2 fraud wires (`$79,000` net loss) while hitting `50.00%` conv. FPR on recurring suppliers |
| **Zelle** | Bank-impersonator active-call scams (`100%` fraud on `PROCEEDED_ANYWAY`) + 2 neobank mule rings (`90.97%` of net loss) | `Z303` (static `$500` rule) | **0.00% capture** on 3 fraud txs (`$2,600` net loss) with `57.14%` conv. FPR on legitimate P2P users |

### 2. Recommended Control Portfolio (Prioritized by Net Loss & Friction Impact)

1. **Retire Static Dollar Thresholds (`R303`, `W303`, `Z303`) in Favor of Behavioral & Counterparty Context:**
   - Replace blunt dollar cutoffs with rules conditioned on `is_first_time_beneficiary`, `payee_registry` history/watchlist status, and transaction-to-baseline ratio (`amount / avg_monthly_outbound_amount`).
   - *Expected impact:* Eliminates `7` false-positive blocks/referrals on recurring commercial wires (`W303`) and everyday P2P users (`Z303`) while catching under-threshold splitting (`$450` `TXZ018`) and outsized first-time international wires (`TXW012` at `11.30×` baseline).
2. **Enforce Mandatory Out-of-Band Callback / Cooling-Off Holds on Wire BEC & ATO Velocity:**
   - Eliminate `CUSTOMER_INSISTED_OVERRIDE` when `beneficiary_instructions_changed_flag = TRUE` on high-value/real-estate wires (`TXW009`, `$60,000` net loss) and mandate pre-registered phone verification.
   - Add a real-time pre-wire velocity block when `LOGIN (NEW_DEVICE)` is followed by `PHONE_NUMBER_CHANGED`, `WIRE_LIMIT_INCREASE`, or `ADD_WIRE_BENEFICIARY` within 60 minutes (`TXW015`, `$31,000` net loss).
3. **Replace Passive Zelle Scam Warnings with Active-Call Dynamic Holds + Mule Fan-In Blocking:**
   - Trigger a 15-minute cooling-off hold when `active_call_detected = TRUE` AND (`recipient_token_age_days < 14` OR `is_me_to_me_claim = TRUE`) rather than allowing click-through (`5/5` fraud on `PROCEEDED_ANYWAY`).
   - Block transfers to tokens exhibiting cross-sender fan-in (`distinct_senders >= 2` in 30 days) paired with `< 14`-day token age or prior fraud reports (`TOK_PHONE_991`, `TOK_EMAIL_882` = `90.97%` of net Zelle loss) while whitelisting established Tier-1 family tokens (`540–600d` age, `$0` fraud).

### 3. Controlled Pilot & Measurement Plan

| Phase | Action | Primary success metrics | Guardrails & rollback criteria |
|---|---|---|---|
| **Days 1–14 (Shadow)** | Score new Wire/Zelle/ACH rules in shadow mode without customer impact | Simulated capture rate, alert volume, overlap with legacy rules | Confirm alert queue capacity `< 2h` Wire / `< 5m` Zelle SLA |
| **Days 15–45 (Champion/Challenger Pilot)** | Route 25%–50% eligible traffic to redesigned rules; keep control cohort on legacy baseline | Net fraud loss bps, dollar capture rate, recall recovery rate (`<24h` SLA) | Roll back if commercial wire STP approval drops `> 3%`, Zelle completion `< 92%`, or ops review SLA breaches `2x` baseline |

---

## Decision Framework & Module Links

Every recommendation in this portfolio follows a 7-step operational structure:
1. **Situation:** business context and decision required.
2. **Evidence:** population, time window, numerator/denominator, and SQL result.
3. **Interpretation:** what changed and which segments or signals explain it.
4. **Options:** potential control changes and expected trade-offs.
5. **Recommendation:** proportionate next action and rationale.
6. **Measurement plan:** success metrics, guardrails, test period, and rollback criteria.
7. **Limitations:** data gaps, label maturity, sample size, and confounding factors.

Deep-dive SQL analyses and findings:
- **ACH Portfolio:** [SYNTHETIC_FINDINGS.md](../documentation/SYNTHETIC_FINDINGS.md) & [Forecast Evaluation Results](../documentation/forecast_evaluation_results.md)
- **Wire Fraud Deep Dive:** [07 — Wire Fraud Analytics](../07_Wire_Fraud_Analytics/README.md)
- **Zelle Fraud Deep Dive:** [08 — Zelle Fraud Analytics](../08_Zelle_Fraud_Analytics/README.md)

All results are synthetic and illustrative; thresholds and policies should be calibrated on representative historical production volume before deployment.
