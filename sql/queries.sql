-- Validation: Quantify transactions occurring before user signup_date
SELECT
    COUNT(*) AS invalid_txns,
    COUNT(DISTINCT t.user_id) AS affected_users,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM transactions), 2) AS pct_of_all_txns,
    COALESCE(ROUND(SUM(t.amount), 2), 0.0) AS invalid_volume_kes
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date < u.signup_date;

-- Question a: Total users, valid (post-signup) transactions, active buyers, and total valid volume
SELECT
    (SELECT COUNT(*) FROM users) AS total_users,
    COUNT(*) AS valid_transactions,
    COUNT(DISTINCT t.user_id) AS active_buyers,
    ROUND(SUM(t.amount), 2) AS total_valid_volume_kes
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date;

-- Question b: Transaction count, unique users, total volume, and average transaction value by product
SELECT
    t.product,
    COUNT(*) AS txn_count,
    COUNT(DISTINCT t.user_id) AS unique_users,
    ROUND(SUM(t.amount), 2) AS total_volume_kes,
    ROUND(AVG(t.amount), 2) AS avg_txn_value_kes
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY t.product
ORDER BY total_volume_kes DESC;

-- Question c: Counties ranked by valid transaction volume and active users
SELECT
    u.county,
    COUNT(DISTINCT u.user_id) AS active_users,
    COUNT(*) AS txn_count,
    ROUND(SUM(t.amount), 2) AS total_volume_kes
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY u.county
ORDER BY total_volume_kes DESC;

-- Question d: Acquisition channels generating more than KES 1,000,000 in valid volume
SELECT
    u.acquisition_channel,
    COUNT(DISTINCT u.user_id) AS active_users,
    COUNT(*) AS txn_count,
    ROUND(SUM(t.amount), 2) AS total_volume_kes
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY u.acquisition_channel
HAVING SUM(t.amount) > 1000000
ORDER BY total_volume_kes DESC;

-- Question e: All acquisition channels including zero-transaction rows via LEFT JOIN and COALESCE
SELECT
    u.acquisition_channel,
    COUNT(DISTINCT u.user_id) AS registered_users,
    COUNT(t.txn_id) AS valid_txn_count,
    COALESCE(ROUND(SUM(t.amount), 2), 0.0) AS total_volume_kes
FROM users u
LEFT JOIN transactions t
    ON u.user_id = t.user_id
   AND t.txn_date >= u.signup_date
GROUP BY u.acquisition_channel
ORDER BY total_volume_kes DESC;

-- Question f: Cumulative daily valid volume and per-user transaction sequence using window functions
SELECT
    t.txn_id,
    t.user_id,
    t.txn_date,
    t.product,
    t.amount,
    ROUND(SUM(t.amount) OVER (ORDER BY t.txn_date, t.txn_id), 2) AS cumulative_volume_kes,
    ROW_NUMBER() OVER (PARTITION BY t.user_id ORDER BY t.txn_date, t.txn_id) AS user_txn_number
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
ORDER BY t.txn_date, t.txn_id
LIMIT 20;

-- Question g: Monthly valid volume, MoM change, and growth classification using CTE, LAG, and CASE WHEN
WITH monthly_vol AS (
    SELECT
        strftime('%Y-%m', t.txn_date) AS txn_month,
        COUNT(*) AS txn_count,
        COUNT(DISTINCT t.user_id) AS active_users,
        ROUND(SUM(t.amount), 2) AS monthly_volume_kes
    FROM transactions t
    JOIN users u ON t.user_id = u.user_id
    WHERE t.txn_date >= u.signup_date
    GROUP BY strftime('%Y-%m', t.txn_date)
),
monthly_lagged AS (
    SELECT
        txn_month,
        txn_count,
        active_users,
        monthly_volume_kes,
        LAG(monthly_volume_kes) OVER (ORDER BY txn_month) AS prev_month_volume_kes
    FROM monthly_vol
)
SELECT
    txn_month,
    txn_count,
    active_users,
    monthly_volume_kes,
    prev_month_volume_kes,
    ROUND(monthly_volume_kes - prev_month_volume_kes, 2) AS mom_diff_kes,
    ROUND(
        100.0 * (monthly_volume_kes - prev_month_volume_kes) / NULLIF(prev_month_volume_kes, 0),
        2
    ) AS mom_growth_pct,
    CASE
        WHEN prev_month_volume_kes IS NULL THEN 'Baseline'
        WHEN monthly_volume_kes > prev_month_volume_kes * 1.10 THEN 'High Growth'
        WHEN monthly_volume_kes >= prev_month_volume_kes THEN 'Moderate Growth'
        ELSE 'Decline'
    END AS growth_tier
FROM monthly_lagged
ORDER BY txn_month;

-- Question h: User spend tiers and neighbor comparison using CTE, CASE WHEN, and LAG
WITH user_totals AS (
    SELECT
        u.user_id,
        u.acquisition_channel,
        COUNT(t.txn_id) AS valid_txns,
        COALESCE(SUM(t.amount), 0.0) AS total_spend_kes
    FROM users u
    LEFT JOIN transactions t
        ON u.user_id = t.user_id
       AND t.txn_date >= u.signup_date
    GROUP BY u.user_id, u.acquisition_channel
),
user_tiers AS (
    SELECT
        user_id,
        acquisition_channel,
        valid_txns,
        total_spend_kes,
        LAG(total_spend_kes) OVER (ORDER BY user_id) AS prev_user_spend_kes,
        CASE
            WHEN total_spend_kes >= 20000 THEN 'High Value'
            WHEN total_spend_kes >= 5000 THEN 'Mid Value'
            WHEN total_spend_kes > 0 THEN 'Low Value'
            ELSE 'Inactive'
        END AS spend_tier
    FROM user_totals
)
SELECT
    spend_tier,
    COUNT(*) AS users_in_tier,
    ROUND(SUM(total_spend_kes), 2) AS tier_volume_kes,
    ROUND(AVG(total_spend_kes - COALESCE(prev_user_spend_kes, 0.0)), 2) AS avg_step_diff_kes
FROM user_tiers
GROUP BY spend_tier
ORDER BY tier_volume_kes DESC;
