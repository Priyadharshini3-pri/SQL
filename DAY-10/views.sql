USE paywave;

-- =====================================================
-- BR-11: Monthly KPI View
-- =====================================================

CREATE OR REPLACE VIEW vw_monthly_kpis AS
SELECT
    DATE_FORMAT(txn_time, '%Y-%m') AS month,

    ROUND(
        SUM(CASE
            WHEN status = 'Success' THEN amount
            ELSE 0
        END), 2
    ) AS monthly_gmv,

    COUNT(*) AS total_transactions,

    SUM(CASE
        WHEN status = 'Success' THEN 1
        ELSE 0
    END) AS successful_transactions,

    ROUND(
        SUM(CASE WHEN status = 'Success' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS success_rate_pct,

    COUNT(DISTINCT CASE
        WHEN status = 'Success' THEN user_id
    END) AS monthly_active_users,

    ROUND(
        SUM(CASE
            WHEN status = 'Success' THEN amount
            ELSE 0
        END)
        /
        NULLIF(
            SUM(CASE WHEN status = 'Success' THEN 1 ELSE 0 END),
            0
        ), 2
    ) AS average_ticket

FROM transactions
GROUP BY DATE_FORMAT(txn_time, '%Y-%m');


-- =====================================================
-- BR-11: Merchant Performance View
-- =====================================================

CREATE OR REPLACE VIEW vw_merchant_performance AS
SELECT
    m.merchant_id,
    m.merchant_name,
    m.category,

    COUNT(DISTINCT CASE
        WHEN t.status = 'Success' THEN t.txn_id
    END) AS successful_transactions,

    ROUND(
        COALESCE(SUM(
            CASE
                WHEN t.status = 'Success' THEN t.amount
                ELSE 0
            END
        ), 0), 2
    ) AS total_gmv,

    ROUND(
        COALESCE(SUM(
            CASE
                WHEN t.status = 'Success'
                THEN t.amount * m.mdr_pct / 100
                ELSE 0
            END
        ), 0), 2
    ) AS mdr_revenue,

    COUNT(DISTINCT r.refund_id) AS total_refunds,

    ROUND(
        COALESCE(SUM(r.refund_amount), 0), 2
    ) AS total_refund_amount

FROM merchants m
LEFT JOIN transactions t
    ON m.merchant_id = t.merchant_id
LEFT JOIN refunds r
    ON t.txn_id = r.txn_id

GROUP BY
    m.merchant_id,
    m.merchant_name,
    m.category,
    m.mdr_pct;


-- Verify both views

SELECT * FROM vw_monthly_kpis;

SELECT * FROM vw_merchant_performance;