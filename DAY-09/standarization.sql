USE paywave;

-- BR-04: Check merchant category variations

SELECT
    category,
    COUNT(*) AS total_merchants
FROM merchants
GROUP BY category
ORDER BY category;


-- BR-04: Check merchant city variations

SELECT
    city,
    COUNT(*) AS total_merchants
FROM merchants
GROUP BY city
ORDER BY city;


-- BR-04: Check user city variations

SELECT
    city,
    COUNT(*) AS total_users
FROM users
GROUP BY city
ORDER BY city;