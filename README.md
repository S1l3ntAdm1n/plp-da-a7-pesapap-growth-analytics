# plp-da-a7-pesapap-growth-analytics

# PesaPap Growth Analytics (`plp-da-a7-pesapap-growth-analytics`)

End-to-end growth analytics, SQLite reporting, customer segmentation, and onboarding A/B test evaluation for **PesaPap**, a Kenyan digital-payments start-up.

---

## Project Summary

This project builds a reproducible analytics pipeline on synthetic PesaPap user, transaction, and experiment data (`seed = 77`) to answer three core business questions for the Head of Growth:

1. **Data Quality & Operational Performance:** Audit raw records in SQLite (`pesapap.db`), quantify pre-signup transaction anomalies (`txn_date < signup_date`), and compute validated KPIs across products, counties, acquisition channels, and months.
2. **Customer Retention & Value:** Segment active users via **RFM (Recency, Frequency, Monetary)** scoring and measure monthly **cohort retention** while flagging incomplete reporting windows (`2026-06`, which ends `2026-06-13`).
3. **Onboarding Experiment Evaluation:** Assess whether the simplified sign-up flow (**Group B**) improves user conversion over the legacy flow (**Group A**) using balance checks, a chi-square test, effect-size lift, and 95% confidence intervals.

---

## Database Schema & Key Relationships

The SQLite database (`pesapap.db`) consists of three relational tables built from the CSV outputs of `generate_data.py`:

| Table | Rows | Primary Key | Foreign Keys | Description & Columns |
| :--- | :--- | :--- | :--- | :--- |
| **`users`** | 3,000 | `user_id` | — | Registered user profiles: `user_id`, `signup_date` (`2026-01-01` to `2026-04-30`), `county` (Nairobi, Mombasa, Kisumu, Nakuru, Eldoret), and `acquisition_channel` (Referral, Social, Agent, Search). |
| **`transactions`** | 12,000 | `txn_id` | `user_id` → `users.user_id` | Payment records: `txn_id`, `user_id`, `txn_date` (`2026-01-15` to `2026-06-13`), `product` (Airtime, Bill Pay, Send Money, Merchant Pay), and `amount` (KES). |
| **`experiment`** | 3,000 | `user_id` | `user_id` → `users.user_id` | Onboarding A/B test assignments and outcomes: `user_id`, `group` (`A` control vs. `B` simplified sign-up), and `converted` (`1` = converted, `0` = not converted). |

> **Data Validation Note:** Because `txn_date` and `signup_date` were generated independently, a subset of rows in `transactions` carries `txn_date < signup_date`. Analytical queries and KPI calculations filter to valid post-signup activity (`txn_date >= signup_date`) and quantify excluded rows separately.

---

## Repository Structure

```text
plp-da-a7-pesapap-growth-analytics/
├── .gitignore               # Excludes *.db and generated *.csv files
├── README.md                # Project documentation, schema, setup, and headline recommendation
├── requirements.txt         # Python dependencies
├── generate_data.py         # Deterministic PesaPap data generator (seed 77)
├── sql/
│   └── queries.sql          # Validation query + SQL business questions (a–h)
├── pesapap_analysis.ipynb   # Full SQLite build, SQL execution, KPIs, RFM, cohorts, and A/B test
└── reports/
    └── growth_memo.md       # One-page executive memo (Result, Impact, Recommendation, Caveats)

```

---

## How to Run

### 1. Clone the Repository & Install Dependencies

```bash
git clone [https://github.com/Simon4702/plp-da-a7-pesapap-growth-analytics.git](https://github.com/Simon4702/plp-da-a7-pesapap-growth-analytics.git)
cd plp-da-a7-pesapap-growth-analytics
pip install -r requirements.txt

```

### 2. Generate the Raw CSV Datasets

Run the unchanged generator (`seed = 77`) to create `users.csv`, `transactions.csv`, and `experiment.csv` locally:

```bash
python generate_data.py

```

### 3. Run the Analysis Notebook

Open `pesapap_analysis.ipynb` in Jupyter or Google Colab and run all cells from top to bottom (**Runtime → Restart and run all**):

* Builds `pesapap.db` in SQLite from the generated CSVs.
* Executes every query in `sql/queries.sql` via `pd.read_sql`.
* Produces the KPI scorecard, metric dictionary, RFM segment breakdown, cohort retention heatmap, and onboarding A/B test statistics.

---

## Headline Recommendation

**Roll out the simplified onboarding screen (Group B) to all new sign-ups, paired with 30-day post-launch guardrails.**

* **Experiment Result:** Group B increased conversion compared with Group A at statistical significance ($\alpha = 0.05$, Pearson chi-square test; exact lift, $p$-value, and 95% confidence interval reported in `pesapap_analysis.ipynb` and `reports/growth_memo.md`).
* **Operational Guardrails:** Track daily sign-up conversion, 7-day first-transaction activation (`txn_date >= signup_date`), KYC drop-off, and fraud rates after full rollout, and fix upstream timestamp logging so transactions cannot precede `signup_date`.

```

### Colab Snippet to Write `README.md` Directly
If you want to create `README.md` from inside your Colab notebook before committing to GitHub:

```python
readme_content = """# PesaPap Growth Analytics (`plp-da-a7-pesapap-growth-analytics`)

End-to-end growth analytics, SQLite reporting, customer segmentation, and onboarding A/B test evaluation for **PesaPap**, a Kenyan digital-payments start-up.

---

## Project Summary

This project builds a reproducible analytics pipeline on synthetic PesaPap user, transaction, and experiment data (`seed = 77`) to answer three core business questions for the Head of Growth:

1. **Data Quality & Operational Performance:** Audit raw records in SQLite (`pesapap.db`), quantify pre-signup transaction anomalies (`txn_date < signup_date`), and compute validated KPIs across products, counties, acquisition channels, and months.
2. **Customer Retention & Value:** Segment active users via **RFM (Recency, Frequency, Monetary)** scoring and measure monthly **cohort retention** while flagging incomplete reporting windows (`2026-06`, which ends `2026-06-13`).
3. **Onboarding Experiment Evaluation:** Assess whether the simplified sign-up flow (**Group B**) improves user conversion over the legacy flow (**Group A**) using balance checks, a chi-square test, effect-size lift, and 95% confidence intervals.

---

## Database Schema & Key Relationships

The SQLite database (`pesapap.db`) consists of three relational tables built from the CSV outputs of `generate_data.py`:

| Table | Rows | Primary Key | Foreign Keys | Description & Columns |
| :--- | :--- | :--- | :--- | :--- |
| **`users`** | 3,000 | `user_id` | — | Registered user profiles: `user_id`, `signup_date` (`2026-01-01` to `2026-04-30`), `county` (Nairobi, Mombasa, Kisumu, Nakuru, Eldoret), and `acquisition_channel` (Referral, Social, Agent, Search). |
| **`transactions`** | 12,000 | `txn_id` | `user_id` → `users.user_id` | Payment records: `txn_id`, `user_id`, `txn_date` (`2026-01-15` to `2026-06-13`), `product` (Airtime, Bill Pay, Send Money, Merchant Pay), and `amount` (KES). |
| **`experiment`** | 3,000 | `user_id` | `user_id` → `users.user_id` | Onboarding A/B test assignments and outcomes: `user_id`, `group` (`A` control vs. `B` simplified sign-up), and `converted` (`1` = converted, `0` = not converted). |

> **Data Validation Note:** Because `txn_date` and `signup_date` were generated independently, a subset of rows in `transactions` carries `txn_date < signup_date`. Analytical queries and KPI calculations filter to valid post-signup activity (`txn_date >= signup_date`) and quantify excluded rows separately.

---

## Repository Structure

```text
plp-da-a7-pesapap-growth-analytics/
├── .gitignore               # Excludes *.db and generated *.csv files
├── README.md                # Project documentation, schema, setup, and headline recommendation
├── requirements.txt         # Python dependencies
├── generate_data.py         # Deterministic PesaPap data generator (seed 77)
├── sql/
│   └── queries.sql          # Validation query + SQL business questions (a–h)
├── pesapap_analysis.ipynb   # Full SQLite build, SQL execution, KPIs, RFM, cohorts, and A/B test
└── reports/
    └── growth_memo.md       # One-page executive memo (Result, Impact, Recommendation, Caveats)

```

---

## How to Run

### 1. Clone the Repository & Install Dependencies

```bash
git clone [https://github.com/Simon4702/plp-da-a7-pesapap-growth-analytics.git](https://github.com/Simon4702/plp-da-a7-pesapap-growth-analytics.git)
cd plp-da-a7-pesapap-growth-analytics
pip install -r requirements.txt

```

### 2. Generate the Raw CSV Datasets

Run the unchanged generator (`seed = 77`) to create `users.csv`, `transactions.csv`, and `experiment.csv` locally:

```bash
python generate_data.py

```

### 3. Run the Analysis Notebook

Open `pesapap_analysis.ipynb` in Jupyter or Google Colab and run all cells from top to bottom (**Runtime → Restart and run all**):

* Builds `pesapap.db` in SQLite from the generated CSVs.
* Executes every query in `sql/queries.sql` via `pd.read_sql`.
* Produces the KPI scorecard, metric dictionary, RFM segment breakdown, cohort retention heatmap, and onboarding A/B test statistics.

---

## Headline Recommendation

**Roll out the simplified onboarding screen (Group B) to all new sign-ups, paired with 30-day post-launch guardrails.**

* **Experiment Result:** Group B increased conversion compared with Group A at statistical significance ($\alpha = 0.05$, Pearson chi-square test; exact lift, $p$-value, and 95% confidence interval reported in `pesapap_analysis.ipynb` and `reports/growth_memo.md`).
* **Operational Guardrails:** Track daily sign-up conversion, 7-day first-transaction activation (`txn_date >= signup_date`), KYC drop-off, and fraud rates after full rollout, and fix upstream timestamp logging so transactions cannot precede `signup_date`.
"""

with open("README.md", "w") as f:
f.write(readme_content.strip() + "\n")
print("README.md written successfully.")

```

```
