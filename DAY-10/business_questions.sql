USE paywave;

-- =====================================================
-- Q2: Which bank and week had the highest failure rate?
-- =====================================================

WITH weekly_bank AS (
    SELECT
        bank_partner,
        YEARWEEK(txn_time, 3) AS year_week,
        COUNT(*) AS total_transactions,
        SUM(CASE WHEN status = 'Failed' THEN 1 ELSE 0 END)
            AS failed_transactions,
        ROUND(
            SUM(CASE WHEN status = 'Failed' THEN 1 ELSE 0 END)
            * 100.0 / COUNT(*), 2
        ) AS failure_rate_pct
    FROM transactions
    GROUP BY bank_partner, YEARWEEK(txn_time, 3)
)
SELECT
    bank_partner,
    year_week,
    total_transactions,
    failed_transactions,
    failure_rate_pct,
    ROUND(
        AVG(failure_rate_pct) OVER (PARTITION BY bank_partner), 2
    ) AS bank_average_failure_rate,
    ROUND(
        failure_rate_pct -
        AVG(failure_rate_pct) OVER (PARTITION BY bank_partner), 2
    ) AS above_bank_average_pct_points
FROM weekly_bank
ORDER BY above_bank_average_pct_points DESC;


-- =====================================================
-- Q4: Which categories drive GMV and MDR revenue?
-- =====================================================

SELECT
    m.category,
    COUNT(DISTINCT m.merchant_id) AS merchant_count,
    COUNT(t.txn_id) AS successful_transactions,
    ROUND(SUM(t.amount), 2) AS total_gmv,
    ROUND(SUM(t.amount * m.mdr_pct / 100), 2) AS mdr_revenue
FROM merchants m
JOIN transactions t
    ON m.merchant_id = t.merchant_id
WHERE t.status = 'Success'
GROUP BY m.category
ORDER BY total_gmv DESC;


-- Q4: Merchant-wise GMV and MDR revenue

SELECT
    m.merchant_id,
    m.merchant_name,
    m.category,
    COUNT(t.txn_id) AS successful_transactions,
    ROUND(COALESCE(SUM(t.amount), 0), 2) AS total_gmv,
    ROUND(
        COALESCE(SUM(t.amount * m.mdr_pct / 100), 0), 2
    ) AS mdr_revenue
FROM merchants m
LEFT JOIN transactions t
    ON m.merchant_id = t.merchant_id
    AND t.status = 'Success'
GROUP BY
    m.merchant_id,
    m.merchant_name,
    m.category,
    m.mdr_pct
ORDER BY total_gmv DESC;


-- =====================================================
-- Q5: Monthly GMV and Monthly Active Users
-- =====================================================

WITH monthly_gmv AS (
    SELECT
        DATE_FORMAT(txn_time, '%Y-%m') AS month,
        ROUND(SUM(amount), 2) AS total_gmv
    FROM transactions
    WHERE status = 'Success'
    GROUP BY DATE_FORMAT(txn_time, '%Y-%m')
),
monthly_users AS (
    SELECT
        DATE_FORMAT(txn_time, '%Y-%m') AS month,
        COUNT(DISTINCT user_id) AS monthly_active_users
    FROM transactions
    WHERE status = 'Success'
    GROUP BY DATE_FORMAT(txn_time, '%Y-%m')
)
SELECT
    g.month,
    g.total_gmv,
    u.monthly_active_users
FROM monthly_gmv g
JOIN monthly_users u
    ON g.month = u.month
ORDER BY g.month;


-- =====================================================
-- Q6: Campaign cashback cost vs GMV supported
-- =====================================================

SELECT
    c.campaign_id,
    c.campaign_name,
    COUNT(t.txn_id) AS successful_transactions,
    COUNT(DISTINCT t.user_id) AS active_users,
    ROUND(COALESCE(SUM(t.amount), 0), 2) AS supported_gmv,
    ROUND(COALESCE(SUM(t.cashback), 0), 2) AS cashback_cost,
    ROUND(
        COALESCE(SUM(t.amount), 0) /
        NULLIF(SUM(t.cashback), 0), 2
    ) AS gmv_per_cashback_rupee
FROM campaigns c
LEFT JOIN transactions t
    ON c.campaign_id = t.campaign_id
    AND t.status = 'Success'
GROUP BY c.campaign_id, c.campaign_name
ORDER BY supported_gmv DESC;


-- =====================================================
-- Q7: Data Quality Summary
-- =====================================================

-- 1. Cashback on failed transactions
SELECT
    'Failed transactions with cashback' AS issue,
    COUNT(*) AS issue_count
FROM transactions
WHERE status = 'Failed'
AND cashback > 0

UNION ALL

-- 2. Refund amount greater than original payment
SELECT
    'Refund amount greater than transaction amount',
    COUNT(*)
FROM refunds r
JOIN transactions t
    ON r.txn_id = t.txn_id
WHERE r.refund_amount > t.amount

UNION ALL

-- 3. Refunds against failed transactions
SELECT
    'Refunds against failed transactions',
    COUNT(*)
FROM refunds r
JOIN transactions t
    ON r.txn_id = t.txn_id
WHERE t.status <> 'Success'

UNION ALL

-- 4. Users with signup after first transaction
SELECT
    'Signup after first transaction',
    COUNT(*)
FROM (
    SELECT
        u.user_id
    FROM users u
    JOIN transactions t
        ON u.user_id = t.user_id
    GROUP BY u.user_id, u.signup_date
    HAVING u.signup_date > MIN(DATE(t.txn_time))
) AS signup_issue

UNION ALL

-- 5. Users with NULL or blank city
SELECT
    'Users with NULL or blank city',
    COUNT(*)
FROM users
WHERE city IS NULL OR TRIM(city) = ''

UNION ALL

-- 6. Merchants with NULL or blank city
SELECT
    'Merchants with NULL or blank city',
    COUNT(*)
FROM merchants
WHERE city IS NULL OR TRIM(city) = '';


-- Q7: Check city variations

SELECT
    city,
    COUNT(*) AS record_count
FROM users
GROUP BY city
ORDER BY city;


-- Q7: Check merchant category variations

SELECT
    category,
    COUNT(*) AS merchant_count
FROM merchants
GROUP BY category
ORDER BY category;


-- Q7: Possible duplicate merchant payments
-- Same user, merchant and amount within 60 seconds

SELECT
    COUNT(*) AS possible_duplicate_pairs
FROM transactions a
JOIN transactions b
    ON a.user_id = b.user_id
    AND a.merchant_id = b.merchant_id
    AND a.amount = b.amount
    AND a.txn_id < b.txn_id
    AND ABS(TIMESTAMPDIFF(SECOND, a.txn_time, b.txn_time)) <= 60
WHERE a.status = 'Success'
AND b.status = 'Success'
AND a.merchant_id IS NOT NULL;