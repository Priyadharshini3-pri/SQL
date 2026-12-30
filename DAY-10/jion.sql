USE paywave;

-- BR-06: Merchant Performance Analysis

WITH payment_summary AS (
    SELECT
        merchant_id,
        COUNT(*) AS successful_payments,
        SUM(amount) AS total_gmv,
        SUM(amount * mdr_pct / 100) AS mdr_revenue
    FROM transactions t
    JOIN merchants m USING (merchant_id)
    WHERE t.status = 'Success'
      AND t.merchant_id IS NOT NULL
    GROUP BY merchant_id
),

refund_summary AS (
    SELECT
        t.merchant_id,
        COUNT(r.refund_id) AS total_refunds,
        SUM(r.refund_amount) AS refund_value
    FROM transactions t
    JOIN refunds r ON t.txn_id = r.txn_id
    WHERE t.status = 'Success'
      AND t.merchant_id IS NOT NULL
    GROUP BY t.merchant_id
)

SELECT
    m.merchant_id,
    m.merchant_name,
    m.category,
    COALESCE(p.successful_payments, 0) AS successful_payments,
    COALESCE(p.total_gmv, 0) AS total_gmv,
    COALESCE(r.total_refunds, 0) AS total_refunds,
    COALESCE(r.refund_value, 0) AS refund_value,
    ROUND(
        COALESCE(r.total_refunds, 0) * 100.0 /
        NULLIF(p.successful_payments, 0), 2
    ) AS refund_rate_pct,
    COALESCE(p.mdr_revenue, 0) AS mdr_revenue
FROM merchants m
LEFT JOIN payment_summary p
    ON m.merchant_id = p.merchant_id
LEFT JOIN refund_summary r
    ON m.merchant_id = r.merchant_id
ORDER BY total_gmv DESC
LIMIT 10;
USE paywave;

-- Q1: Identify suspicious merchants by refund rate

WITH payment_summary AS (
    SELECT
        merchant_id,
        COUNT(*) AS successful_payments
    FROM transactions
    WHERE status = 'Success'
      AND merchant_id IS NOT NULL
    GROUP BY merchant_id
),

refund_summary AS (
    SELECT
        t.merchant_id,
        COUNT(r.refund_id) AS total_refunds
    FROM transactions t
    JOIN refunds r ON t.txn_id = r.txn_id
    WHERE t.status = 'Success'
      AND t.merchant_id IS NOT NULL
    GROUP BY t.merchant_id
)

SELECT
    m.merchant_id,
    m.merchant_name,
    m.category,
    p.successful_payments,
    COALESCE(r.total_refunds, 0) AS total_refunds,
    ROUND(
        COALESCE(r.total_refunds, 0) * 100.0 /
        p.successful_payments, 2
    ) AS refund_rate_pct
FROM merchants m
JOIN payment_summary p
    ON m.merchant_id = p.merchant_id
LEFT JOIN refund_summary r
    ON m.merchant_id = r.merchant_id
WHERE p.successful_payments >= 30
ORDER BY refund_rate_pct DESC;

-- Q1: Monthly refund rate of the top suspicious merchant

WITH merchant_refunds AS (
    SELECT
        t.merchant_id,
        COUNT(DISTINCT t.txn_id) AS successful_payments,
        COUNT(r.refund_id) AS total_refunds
    FROM transactions t
    LEFT JOIN refunds r
        ON t.txn_id = r.txn_id
    WHERE t.status = 'Success'
      AND t.merchant_id IS NOT NULL
    GROUP BY t.merchant_id
    HAVING COUNT(DISTINCT t.txn_id) >= 30
),

top_merchant AS (
    SELECT merchant_id
    FROM merchant_refunds
    ORDER BY total_refunds * 100.0 / successful_payments DESC
    LIMIT 1
)

SELECT
    DATE_FORMAT(t.txn_time, '%Y-%m') AS month,
    COUNT(DISTINCT t.txn_id) AS successful_payments,
    COUNT(r.refund_id) AS total_refunds,
    ROUND(
        COUNT(r.refund_id) * 100.0 /
        COUNT(DISTINCT t.txn_id), 2
    ) AS refund_rate_pct
FROM transactions t
JOIN top_merchant tm
    ON t.merchant_id = tm.merchant_id
LEFT JOIN refunds r
    ON t.txn_id = r.txn_id
WHERE t.status = 'Success'
GROUP BY DATE_FORMAT(t.txn_time, '%Y-%m')
ORDER BY month;

-- Q1: Most common refund reason for top suspicious merchant

WITH merchant_summary AS (
    SELECT
        t.merchant_id,
        COUNT(DISTINCT t.txn_id) AS successful_payments,
        COUNT(r.refund_id) AS total_refunds
    FROM transactions t
    LEFT JOIN refunds r
        ON t.txn_id = r.txn_id
    WHERE t.status = 'Success'
      AND t.merchant_id IS NOT NULL
    GROUP BY t.merchant_id
    HAVING COUNT(DISTINCT t.txn_id) >= 30
),

top_merchant AS (
    SELECT merchant_id
    FROM merchant_summary
    ORDER BY total_refunds * 100.0 / successful_payments DESC
    LIMIT 1
)

SELECT
    r.reason,
    COUNT(*) AS refund_count
FROM top_merchant tm
JOIN transactions t
    ON t.merchant_id = tm.merchant_id
JOIN refunds r
    ON t.txn_id = r.txn_id
GROUP BY r.reason
ORDER BY refund_count DESC;
-- BR-03: Refund amount greater than original payment

SELECT
    r.refund_id,
    r.txn_id,
    t.amount AS original_amount,
    r.refund_amount,
    r.refund_amount - t.amount AS excess_refund
FROM refunds r
JOIN transactions t
    ON r.txn_id = t.txn_id
WHERE r.refund_amount > t.amount;


-- BR-03: Refunds against failed transactions

SELECT
    r.refund_id,
    r.txn_id,
    t.status,
    r.refund_amount,
    r.reason
FROM refunds r
JOIN transactions t
    ON r.txn_id = t.txn_id
WHERE t.status <> 'Success';
-- BR-03: Users who signed up after their first transaction

SELECT
    u.user_id,
    u.full_name,
    u.signup_date,
    MIN(DATE(t.txn_time)) AS first_transaction_date
FROM users u
JOIN transactions t
    ON u.user_id = t.user_id
GROUP BY
    u.user_id,
    u.full_name,
    u.signup_date
HAVING u.signup_date > MIN(DATE(t.txn_time))
ORDER BY first_transaction_date;

-- Q3: Campaign-wise 60-day retention analysis

WITH cohort_users AS (
    SELECT
        user_id,
        signup_campaign,
        signup_date
    FROM users
    WHERE signup_date <= '2025-10-31'
),

retained_users AS (
    SELECT
        cu.user_id,
        cu.signup_campaign
    FROM cohort_users cu
    WHERE EXISTS (
        SELECT 1
        FROM transactions t
        WHERE t.user_id = cu.user_id
          AND t.status = 'Success'
          AND DATEDIFF(DATE(t.txn_time), cu.signup_date)
              BETWEEN 31 AND 60
    )
)

SELECT
    COALESCE(cu.signup_campaign, 'Organic') AS signup_source,
    COUNT(DISTINCT cu.user_id) AS total_users,
    COUNT(DISTINCT ru.user_id) AS retained_users,
    ROUND(
        COUNT(DISTINCT ru.user_id) * 100.0 /
        COUNT(DISTINCT cu.user_id), 2
    ) AS retention_rate_pct
FROM cohort_users cu
LEFT JOIN retained_users ru
    ON cu.user_id = ru.user_id
GROUP BY cu.signup_campaign
ORDER BY retention_rate_pct DESC;
-- Q3: FIRST100 campaign cashback cost per retained user

WITH first100_users AS (
    SELECT user_id, signup_date
    FROM users
    WHERE signup_campaign = 'FIRST100'
      AND signup_date <= '2025-10-31'
),

retained_users AS (
    SELECT
        f.user_id
    FROM first100_users f
    WHERE EXISTS (
        SELECT 1
        FROM transactions t
        WHERE t.user_id = f.user_id
          AND t.status = 'Success'
          AND DATEDIFF(DATE(t.txn_time), f.signup_date)
              BETWEEN 31 AND 60
    )
),

cashback_summary AS (
    SELECT
        SUM(t.cashback) AS total_cashback
    FROM transactions t
    JOIN first100_users f
        ON t.user_id = f.user_id
    WHERE t.status = 'Success'
)

SELECT
    (SELECT COUNT(*) FROM first100_users) AS total_first100_users,
    (SELECT COUNT(*) FROM retained_users) AS retained_users,
    COALESCE((SELECT total_cashback FROM cashback_summary), 0)
        AS total_cashback,
    ROUND(
        COALESCE((SELECT total_cashback FROM cashback_summary), 0) /
        NULLIF((SELECT COUNT(*) FROM retained_users), 0),
        2
    ) AS cashback_cost_per_retained_user;
    -- BR-08: Referral Analysis

SELECT
    referrer.user_id AS referrer_id,
    referrer.full_name AS referrer_name,
    COUNT(referred.user_id) AS total_referrals
FROM users referrer
JOIN users referred
    ON referred.referred_by = referrer.user_id
GROUP BY
    referrer.user_id,
    referrer.full_name
ORDER BY total_referrals DESC
LIMIT 10;
-- BR-09: User-level summary using CTE

WITH payment_summary AS (
    SELECT
        user_id,

        COUNT(CASE WHEN status = 'Success' THEN 1 END)
            AS successful_payments,

        SUM(CASE WHEN status = 'Success' THEN amount ELSE 0 END)
            AS total_gmv,

        COUNT(CASE WHEN status = 'Failed' THEN 1 END)
            AS failed_transactions,

        MIN(CASE WHEN status = 'Success' THEN DATE(txn_time) END)
            AS first_payment_date,

        MAX(CASE WHEN status = 'Success' THEN DATE(txn_time) END)
            AS last_payment_date

    FROM transactions
    GROUP BY user_id
),

refund_summary AS (
    SELECT
        t.user_id,
        COUNT(r.refund_id) AS total_refunds,
        SUM(r.refund_amount) AS total_refund_value
    FROM transactions t
    JOIN refunds r
        ON t.txn_id = r.txn_id
    GROUP BY t.user_id
)

SELECT
    u.user_id,
    u.full_name,

    COALESCE(p.successful_payments, 0) AS successful_payments,
    COALESCE(p.total_gmv, 0) AS total_gmv,
    COALESCE(p.failed_transactions, 0) AS failed_transactions,

    COALESCE(r.total_refunds, 0) AS total_refunds,
    COALESCE(r.total_refund_value, 0) AS total_refund_value,

    p.first_payment_date,
    p.last_payment_date

FROM users u
LEFT JOIN payment_summary p
    ON u.user_id = p.user_id
LEFT JOIN refund_summary r
    ON u.user_id = r.user_id
ORDER BY total_gmv DESC;

-- BR-09: Top 3 merchants in each category

WITH merchant_gmv AS (
    SELECT
        m.merchant_id,
        m.merchant_name,
        m.category,
        SUM(t.amount) AS total_gmv
    FROM merchants m
    JOIN transactions t
        ON m.merchant_id = t.merchant_id
    WHERE t.status = 'Success'
    GROUP BY
        m.merchant_id,
        m.merchant_name,
        m.category
),

ranked_merchants AS (
    SELECT
        merchant_id,
        merchant_name,
        category,
        total_gmv,
        DENSE_RANK() OVER (
            PARTITION BY category
            ORDER BY total_gmv DESC
        ) AS merchant_rank
    FROM merchant_gmv
)

SELECT *
FROM ranked_merchants
WHERE merchant_rank <= 3
ORDER BY category, merchant_rank;

-- BR-09: Month-on-Month GMV Growth

WITH monthly_gmv AS (
    SELECT
        DATE_FORMAT(txn_time, '%Y-%m') AS month,
        SUM(amount) AS total_gmv
    FROM transactions
    WHERE status = 'Success'
    GROUP BY DATE_FORMAT(txn_time, '%Y-%m')
),

gmv_comparison AS (
    SELECT
        month,
        total_gmv,
        LAG(total_gmv) OVER (
            ORDER BY month
        ) AS previous_month_gmv
    FROM monthly_gmv
)

SELECT
    month,
    total_gmv,
    previous_month_gmv,
    ROUND(
        (total_gmv - previous_month_gmv) * 100.0 /
        NULLIF(previous_month_gmv, 0),
        2
    ) AS mom_growth_pct
FROM gmv_comparison
ORDER BY month;
-- BR-09: Cumulative Monthly Running GMV

WITH monthly_gmv AS (
    SELECT
        DATE_FORMAT(txn_time, '%Y-%m') AS month,
        SUM(amount) AS monthly_gmv
    FROM transactions
    WHERE status = 'Success'
    GROUP BY DATE_FORMAT(txn_time, '%Y-%m')
)

SELECT
    month,
    monthly_gmv,
    SUM(monthly_gmv) OVER (
        ORDER BY month
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS running_gmv
FROM monthly_gmv
ORDER BY month;
