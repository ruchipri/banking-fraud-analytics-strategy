# Synthetic Dataset — Validated Expected Findings

**Status:** Deterministic dataset generated and its expected results independently recalculated from the sample records. These figures are synthetic and illustrative. The SQL has been reviewed for consistency with the documented Snowflake schema, but has not yet been executed in a live Snowflake account.

## Dataset contents

- 36 ACH transactions across October–December 2026.
- 12 fictional customers.
- 7 claim rows representing 6 confirmed-fraud transactions (one fraud transaction has two claim rows to test one-to-many joins).
- 36 transaction review outcomes.
- 5 customer events, including one reset → new payee → ACH transfer sequence.
- 6 forecast evaluation periods.

## Case study 1 — November ACH portfolio

| Date | ACH count | Transaction amount | Confirmed fraud | Fraud loss |
|---|---:|---:|---:|---:|
| Nov 1 | 3 | $2,250 | 1 | $800 |
| Nov 2 | 3 | $3,750 | 0 | $0 |
| Nov 3 | 3 | $9,100 | 1 | $4,200 |
| Nov 4 | 3 | $6,250 | 0 | $0 |
| **Total** | **12** | **$21,350** | **2** | **$5,000** |

November fraud rate = 2 / 12 = **16.67%**. The largest daily loss in this sample is November 3 ($4,200). Using only prior observed days, November 3 has a sample Z-score of approximately **6.72** against November 1–2. The claim table contains two rows for TX003, so aggregating claims by transaction before joining is necessary to avoid inflating transaction counts and amounts.

## Case study 2 — Rule performance

Detection is defined here as a transaction with a final FRAUD review outcome and a DECLINED or REVIEW decision. The legitimate-share metric uses all DECLINED or REVIEW transactions as its denominator.

| Rule | Evaluated | Confirmed fraud | Fraud detected | Capture | Approval | Legitimate share of blocked/referred |
|---|---:|---:|---:|---:|---:|---:|
| R101 | 12 | 2 | 2 | 100.00% | 75.00% | 33.33% |
| R202 | 12 | 1 | 1 | 100.00% | 75.00% | 66.67% |
| R303 | 12 | 3 | 2 | 66.67% | 58.33% | 60.00% |

R303 is the clearest candidate for review: it has the lowest capture rate and approval rate, while 60% of its declined/referred transactions were ultimately legitimate. This is a small synthetic sample, not enough evidence to change a real rule without further segmentation and controlled testing.

## Case study 3 — ATO sequence

The event sequence query should return **one candidate transfer: TX020**, customer C008, $4,200. The sample events contain a login, password reset, and payee addition on a new device/IP, followed by an ACH transfer within 30 minutes of payee addition. This is a candidate for step-up authentication or investigation, not proof of account takeover.

## Case study 4 — Monthly fraud trend

| Month | Confirmed fraud loss |
|---|---:|
| October 2026 | $3,700 |
| November 2026 | $5,000 |
| December 2026 | $5,300 |

Loss increased $1,300 (35.14%) from October to November, then $300 (6.00%) from November to December. The sample has only three months and should not be treated as a reliable seasonal trend. The linear regression query should produce an illustrative January 2027 forecast of approximately **$6,266.67** (slope $800 per month; R² approximately 0.885). This is a demonstration of regression syntax, not a dependable business forecast.

## Case study 5 — Forecast evaluation

The six supplied forecast periods produce:

- MAE: **$200.00**
- RMSE: **$230.94**
- MAPE: **5.25%**
- Mean forecast error (actual − forecast): **+$100.00**

The positive mean error indicates underforecasting on average in this sample. This is a pre-populated evaluation example; it does not claim that the linear model was trained on a separate holdout.

## Case study 6 — Business interpretation

1. Prioritize R303 for deeper review because capture and approval are weaker and legitimate referrals are elevated.
2. Investigate the November 3 loss spike and the TX020 event sequence; do not auto-decline solely on one signal.
3. Add segment-level analysis and a controlled test before recommending policy changes.
4. Keep forecast outputs as planning inputs and monitor forecast bias over additional periods.

## Reproducibility checks

Expected counts after running `sql/00_setup_synthetic_data.sql`:
- transactions: 36
- fraud_claims: 7
- customers: 12
- transaction_reviews: 36
- customer_events: 5
- forecast_results: 6

The November portfolio query should total 12 transactions, $21,350 transaction amount, 2 confirmed fraud transactions, and $5,000 confirmed loss.

## Customer-tenure segmentation (all 36 sample transactions)

| Tenure segment | Transactions | Transaction amount | Confirmed fraud | Fraud loss | Fraud rate |
|---|---:|---:|---:|---:|---:|
| New (<6 months) | 12 | $18,960 | 3 | $7,500 | 25.00% |
| Established (6+ months) | 24 | $42,400 | 3 | $6,500 | 12.50% |

The new-customer segment has twice the observed fraud rate in this small sample and slightly higher total loss despite half the transaction count. This supports further review of onboarding and early-tenure controls, not an automatic policy change.
