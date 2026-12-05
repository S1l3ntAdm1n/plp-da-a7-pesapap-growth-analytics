[growth_memo.md](https://github.com/user-attachments/files/35904876/growth_memo.md)
# PesaPap Onboarding Experiment — Growth Memo

## Result
In the 3,000-user onboarding experiment (Group A control vs. Group B simplified sign-up screen), conversion rose from **10.46%** (151/1443 in Group A) to **13.81%** (215/1557 in Group B). This represents a relative lift of **32.0%** and an absolute lift of **3.34%** (95% CI: **1.01%** to **5.67%**). A Pearson chi-square test yields $\chi^2 = 7.82$ ($p = 0.0052$), which is statistically significant at $\alpha = 0.05$.

## Impact
Across a baseline of **3,000 monthly onboarding users**, a **3.34%** conversion lift adds roughly **100 incremental converted users per month** (conservative 95% CI lower bound: **~30 users/month**). Using our valid post-signup ARPU as a directional benchmark, incremental active users support higher downstream transaction volume—contingent on post-signup activation and payment completion.

## Recommendation
**Roll out the simplified sign-up screen (Group B) to 100% of new sign-ups**, paired with post-launch guardrails: monitor daily sign-up conversion, first-transaction activation rate within 7 days, KYC/verification drop-offs, and fraud/chargeback rates during the first 30 days.

## Caveats
- **Data validation anomaly:** A share of rows in `transactions.csv` has `txn_date < signup_date`; behavioral and cohort metrics filter to `txn_date >= signup_date` to prevent pre-signup leakage, and raw ingestion timestamps should be audited.
- **Partial final month:** Transactions run through `2026-06-13`, making June 2026 retention and monthly totals incomplete.
- **Experiment scope & synthetic generator:** Data comes from the deterministic generator (`seed=77`) and does not model external seasonality, marketing spend/CAC, or long-term 90-day retention after sign-up.
