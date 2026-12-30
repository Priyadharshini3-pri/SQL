USE paywave;

-- BR-03: 1. Check duplicate transaction IDs

SELECT
    txn_id,
    COUNT(*) AS duplicate_count
FROM transactions
GROUP BY txn_id
HAVING COUNT(*) > 1;


-- BR-03: 2. Cashback on failed payments

SELECT
    COUNT(*) AS failed_cashback_count,
    SUM(cashback) AS total_failed_cashback
FROM transactions
WHERE status = 'Failed'
AND cashback > 0;


-- BR-03: 3. Refunds greater than original payment

SELECT
    r.refund_id,
    r.txn_id,
    r.refund_amount,
    t.amount AS original_amount
FROM refunds r
JOIN transactions t
    ON r.txn_id = t.txn_id
WHERE r.refund_amount > t.amount;


-- BR-03: 4. Refunds against failed payments

SELECT
    COUNT(*) AS failed_payment_refunds
FROM refunds r
JOIN transactions t
    ON r.txn_id = t.txn_id
WHERE t.status <> 'Success';


-- BR-03: 5. Users signup after first transaction

SELECT
    u.user_id,
    u.signup_date,
    MIN(DATE(t.txn_time)) AS first_transaction_date
FROM users u
JOIN transactions t
    ON u.user_id = t.user_id
GROUP BY u.user_id, u.signup_date
HAVING u.signup_date > MIN(DATE(t.txn_time));


-- BR-03: 6. NULL or blank user cities

SELECT COUNT(*) AS null_city_count
FROM users
WHERE city IS NULL OR TRIM(city) = '';


-- BR-03: 7. City variations

SELECT
    city,
    COUNT(*) AS total_users
FROM users
GROUP BY city
ORDER BY city;


-- BR-03: 8. Merchant category variations

SELECT
    category,
    COUNT(*) AS total_merchants
FROM merchants
GROUP BY category
ORDER BY category;