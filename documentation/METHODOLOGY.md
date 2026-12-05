# Project Methodology

## 1. Frame the business question
Define the decision the analysis should support: investigate a spike, tune a control, prioritize a segment, or plan loss capacity.

## 2. Validate the data grain
Document what one row represents in each table. Aggregate one-to-many tables (such as claims or reviews) before joining to transaction-level data.

## 3. Define the population
State product, date range, decision status, customer segments, and exclusions. Avoid comparing inconsistent populations.

## 4. Calculate transparent metrics
Show numerators and denominators. Use NULLIF to protect division and label nonstandard denominators clearly.

## 5. Investigate drivers
Break results down by customer tenure, amount band, device, IP, destination, rule, and time. Treat signals as investigation leads, not proof of fraud.

## 6. Validate trends and forecasts
Check missing dates, outliers, data completeness, seasonality, and training/test separation. Compare forecasts with a simple baseline.

## 7. Recommend proportionate action
Balance fraud-loss reduction with approval, false positives, operational workload, and customer experience. Propose a controlled test and monitoring plan.

## 8. Communicate limitations
Synthetic examples are illustrative. Small samples, delayed labels, changing fraud patterns, and confounding factors can materially affect conclusions.
