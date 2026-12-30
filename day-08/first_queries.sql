USE paywave;

-- BR-02: Display merchant records
SELECT *
FROM merchants
LIMIT 10;


-- BR-02: Display user records
SELECT *
FROM users
LIMIT 10;


-- BR-02: Display transaction records
SELECT *
FROM transactions
LIMIT 10;


-- BR-02: Count transactions by status
SELECT
    status,
    COUNT(*) AS total_transactions
FROM transactions
GROUP BY status;


-- BR-02: Count transactions by type
SELECT
    txn_type,
    COUNT(*) AS total_transactions
FROM transactions
GROUP BY txn_type;


-- BR-02: Display refund records
SELECT *
FROM refunds
LIMIT 10;