# 08 — Zelle Fraud Analytics (Real-Life Practice Case)

**Scenario:** You are a Fraud Strategy Lead covering instant P2P payments (Zelle). Over Q4 2026, customer escalations spiked around "Bank Impersonator / Me-to-Me" scams—fraudsters call victims pretending to be the bank's fraud department, coach them to send funds to a "safe" Zelle phone or email token while staying on an active call, and instruct them to click through in-app scam warnings. At the same time, a blunt `$500` first-time-recipient rule (`Z303`) is frustrating everyday P2P users.

**Your mandate:** Separate Reg E unauthorized ATO losses from authorized impersonation scams, uncover the shared mule-token network receiving funds across unrelated victims, measure whether current scam warnings actually stop fraud, and design targeted controls to replace `Z303`.

---

## Domain Context (Zelle & Instant P2P Fraud)

- **Reg E Unauthorized ATO vs. Authorized Impersonation Scams:** Under Regulation E, unauthorized electronic transfers (`UNAUTHORIZED_ATO`) carry mandatory **Bank liability**, whereas scams where the customer physically taps Send (`AUTHORIZED_SCAM_IMPERSONATION`) have historically had complex reimbursement rules—though bank-impersonation claims and *"me-to-me"* spoofing (`is_me_to_me_claim = TRUE`) increasingly drive bank-absorbed reimbursements and regulatory scrutiny.
- **Mule Token Fan-In & Split-Amount Evasion:** Mules register fresh tokens (`recipient_token_age_days < 14`) at neobank/fintech FIs and receive payouts from multiple unrelated senders. Attackers also coach victims to split transfers (`TXZ004` + `TXZ005` 11 minutes apart) or stay just under static thresholds (`$450` on `TXZ018` vs. `Z303`'s `$500` cutoff).
- **Dynamic Friction vs. Passive Warnings:** Passive interstitial warnings (`PROCEEDED_ANYWAY`) frequently fail when a scammer is actively coaching the victim on a live phone call (`active_call_detected = TRUE`).

---

## Tables Used

- Core enhanced tables (from [`databricks/00_setup_synthetic_data.sql`](../databricks/00_setup_synthetic_data.sql)): `transactions` (`product_type = 'ZELLE'`, `channel`, `is_first_time_beneficiary`), `customers` (`age_band`, `tenure_months`), `fraud_claims` (`claim_type`, `recovery_amount`, `liability_party`), `transaction_reviews`, `customer_events`.
- New tables (from [`databricks/01_setup_wire_zelle_data.sql`](../databricks/01_setup_wire_zelle_data.sql)):
  - `zelle_details` (sender & recipient token age, token type, recipient FI, `is_me_to_me_claim`, `scam_warning_shown`, `scam_warning_action`, `active_call_detected`)
  - `payee_registry` (external FI type, prior fraud reports, watchlist status via `transactions.destination_account = payee_registry.recipient_id`)
  - `rule_metadata` (rule names, actions, and control types for `Z101`, `Z202`, `Z303`)

---

## Hands-On SQL Practice Exercises

Open the starter templates in [`databricks/`](../databricks/), write your SQL in Databricks SQL Editor, run them against your sandbox schema, and verify your totals against the self-check checkpoints below.

### Exercise 8.1 — Zelle Claim Typology, Liability Mix & Gross vs. Net Loss
- **Starter template:** [`databricks/zelle_scam_vs_ato_breakdown.sql`](../databricks/zelle_scam_vs_ato_breakdown.sql)
- **Questions to answer:**
  1. Across all 24 Zelle transactions, what is the split of confirmed fraud count, prevented dollars, gross realized loss, recovered dollars, and net realized loss across `claim_type` (`AUTHORIZED_SCAM_IMPERSONATION`, `UNAUTHORIZED_ATO`, `FIRST_PARTY_FRIENDLY`)?
  2. How much net loss is currently absorbed by `BANK` vs. `CUSTOMER`?
- **Self-check checkpoints (Q4 2026, all 24 Zelle transactions):**
  - Total Zelle volume: **24** transactions (**`$17,315`**); Confirmed fraud: **8** transactions (**`$10,550`** total fraud exposure)
  - Prevented (`TXZ014`, `TXZ016`): **2** transactions, **`$2,950`** prevented
  - Gross realized: **6** transactions, **`$7,600`** gross realized (`$400` recovered on `TXZ009`, **`$7,200`** net realized loss)
  - Bank-borne net realized loss (`TXZ004`, `TXZ005`, `TXZ009`, `TXZ013`): **`$6,100`** (**84.72%** of net realized Zelle loss!)

### Exercise 8.2 — Fan-In Mule Token Ring & Watchlist Network Detection
- **Starter template:** [`databricks/zelle_mule_network_detection.sql`](../databricks/zelle_mule_network_detection.sql)
- **Questions to answer:**
  1. Aggregate Zelle activity by `recipient_token` (joined to `payee_registry`) to compute `distinct_senders`, `total_tx_count`, `confirmed_fraud_tx_count`, `min_token_age_days`, `total_sent_volume`, and `net_realized_loss`.
  2. Which two recipient tokens exhibit multi-sender fan-in combined with new-token age and shared fintech FI concentration—and which two multi-sender tokens are benign family sharing (`540–600d` age, Tier-1 bank, `0` fraud)?
- **Self-check checkpoints:**
  - `TOK_PHONE_991` (`PHONE`, `FI_FINTECH_09`, age `4–9` days, watchlist): **3** distinct senders (`C019`, `C020`, `C022`), **4** transactions, **4** confirmed fraud, **`$4,600`** net realized loss (`$1,500` prevented on `TXZ016`)
  - `TOK_EMAIL_882` (`EMAIL`, `FI_FINTECH_09`, age `2–6` days, watchlist): **2** distinct senders (`C021`, `C022`), **3** transactions, **3** confirmed fraud, **`$1,950`** net realized loss (`$1,450` prevented on `TXZ014`)
  - Benign family multi-sender tokens (`TOK_PHONE_101` & `TOK_PHONE_107`): **2** distinct senders each, `540–600` day token age, **`$0`** fraud loss (showing why fan-in rules should filter on token age / FI risk / watchlist, not sender count alone)
  - Together, the **2 mule tokens** drive **7 of 8** confirmed Zelle fraud transactions and **`$6,550` of `$7,200` (90.97%)** of net realized Zelle loss!

### Exercise 8.3 — Scam Warning Friction, Burst Velocity & Rule Performance
- **Starter template:** [`databricks/zelle_friction_and_velocity.sql`](../databricks/zelle_friction_and_velocity.sql)
- **Questions to answer:**
  1. Compare fraud capture across `(scam_warning_shown, scam_warning_action, active_call_detected)`: how often did `PROCEEDED_ANYWAY` still result in confirmed fraud when `active_call_detected = TRUE`?
  2. Using `LAG()` over `customer_id`, detect rapid sub-15-minute repeat Zelle sends AND link `customer_events` (`LOGIN` → `PASSWORD_RESET` → `MFA_METHOD_CHANGED`) to `TXZ013`/`TXZ014`.
  3. Compute full rule KPIs (`Z101`, `Z202`, `Z303`). Why is `Z303` both noisy and easily bypassed?
- **Self-check checkpoints:**
  - Sub-15-minute repeat Zelle bursts: **2** pairs — `C019` (`TXZ004 → TXZ005` in **11 minutes**) and `C021` (`TXZ013 → TXZ014` in **6 minutes**, preceded by password + MFA reset)
  - Transactions with `scam_warning_shown = TRUE` and `active_call_detected = TRUE`: **6** transactions (`5` `PROCEEDED_ANYWAY` — **100% fraud**; `1` `CANCELLED` on `TXZ020`)
  - Rule KPIs: `Z101` (**100.00%** capture, **0.00%** legit blocked/referred share), `Z202` (**25.00%** capture, **66.67%** legit blocked/referred share), `Z303` (**0.00%** capture on 3 fraud txs — missed `$1,500` ATO, `$450` under-$500 evasion, and `$650` friendly fraud — with **100.00%** legit blocked/referred share / **57.14%** conventional FPR!)

---

## Strategy & Executive Decision Prompt

After running your queries, prepare a concise 1-page strategy recommendation answering:
1. **Hard Stop vs. Soft Warning:** When `active_call_detected = TRUE` AND `recipient_token_age_days < 14` (or `is_me_to_me_claim = TRUE`), why is a passive `"Proceed Anyway"` warning insufficient? Should the bank enforce a **cooling-off hold**, **outbound call-back**, or **hard block**?
2. **Real-Time Mule Fan-In & Watchlist Rule:** What cross-customer velocity rule (e.g., `>= 2` distinct senders to a `< 14`-day token in 30 days or `prior_fraud_reports_count >= 1`) would have stopped `TXZ009`, `TXZ016`, and `TXZ018` before payout?
3. **Replacing `Z303`:** How would you retire the blunt `$500` threshold (`Z303`) to stop blocking legitimate rent/contractor/gift sends while closing the `$450` split-amount evasion (`TXZ018`) and catching `MFA_METHOD_CHANGED` ATOs (`TXZ013`)?
4. **Friendly Fraud Separation:** `TXZ022` (`$650` to an established 410-day token, normal device, no call, no warning) is `FIRST_PARTY_FRIENDLY`. Why must it be excluded from scam-rule tuning?
5. **Rollout & Guardrails:** What customer-friction, legitimate-completion, and call-center queue guardrails would you track during rollout?
