USE paywave;

-- BR-05: Monthly GMV
SELECT
    DATE_FORMAT(txn_time, '%Y-%m') AS month,
    SUM(amount) AS monthly_gmv
FROM transactions
WHERE status = 'Success'
GROUP BY DATE_FORMAT(txn_time, '%Y-%m')
ORDER BY month;

-- BR-05: Overall Success Rate
SELECT
    COUNT(CASE WHEN status = 'Success' THEN 1 END) AS successful_transactions,
    COUNT(*) AS total_transactions,
    ROUND(
        COUNT(CASE WHEN status = 'Success' THEN 1 END) * 100.0 / COUNT(*),
        2
    ) AS success_rate_pct
FROM transactions;

-- BR-05: Monthly Active Users (MAU)
SELECT
    DATE_FORMAT(txn_time, '%Y-%m') AS month,
    COUNT(DISTINCT user_id) AS monthly_active_users
FROM transactions
WHERE status = 'Success'
GROUP BY DATE_FORMAT(txn_time, '%Y-%m')
ORDER BY month;

-- BR-05: Average Ticket Size
SELECT
    DATE_FORMAT(txn_time, '%Y-%m') AS month,
    ROUND(SUM(amount) / COUNT(*), 2) AS average_ticket
FROM transactions
WHERE status = 'Success'
GROUP BY DATE_FORMAT(txn_time, '%Y-%m')
ORDER BY month;
-- BR-05: GMV by Transaction Type
SELECT
    txn_type,
    COUNT(*) AS successful_transactions,
    SUM(amount) AS total_gmv
FROM transactions
WHERE status = 'Success'
GROUP BY txn_type
ORDER BY total_gmv DESC;


-- BR-05: GMV by Merchant Category
SELECT
    m.category,
    COUNT(t.txn_id) AS successful_transactions,
    SUM(t.amount) AS total_gmv
FROM transactions t
JOIN merchants m
    ON t.merchant_id = m.merchant_id
WHERE t.status = 'Success'
GROUP BY m.category
ORDER BY total_gmv DESC;

-- BR-05: Average Ticket by Transaction Type
SELECT
    txn_type,
    ROUND(AVG(amount), 2) AS average_ticket
FROM transactions
WHERE status = 'Success'
GROUP BY txn_type
ORDER BY average_ticket DESC;


-- BR-05: Average Ticket by Merchant Category
SELECT
    m.category,
    ROUND(AVG(t.amount), 2) AS average_ticket
FROM transactions t
JOIN merchants m
    ON t.merchant_id = m.merchant_id
WHERE t.status = 'Success'
GROUP BY m.category
ORDER BY average_ticket DESC;