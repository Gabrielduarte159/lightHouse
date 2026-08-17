WITH payments_por_order AS (
    SELECT
        order_id,
        SUM(amount) AS payment_amount
    FROM payments
    GROUP BY order_id
),
resumo AS (
    SELECT
        o.status AS order_status,
        COUNT(*) AS quantidade_orders,
        SUM(o.total) AS order_total,
        COUNT(p.order_id) AS quantidade_payments,
        COALESCE(SUM(p.payment_amount), 0) AS payment_amount
    FROM orders o
    LEFT JOIN payments_por_order p ON p.order_id = o.id
    GROUP BY o.status
),
resumo_com_total AS (
    SELECT order_status, quantidade_orders, order_total, quantidade_payments, payment_amount
    FROM resumo
    UNION ALL
    SELECT
        'TOTAL' AS order_status,
        SUM(quantidade_orders),
        SUM(order_total),
        SUM(quantidade_payments),
        SUM(payment_amount)
    FROM resumo
)
SELECT
    order_status,
    quantidade_orders,
    REPLACE(REPLACE(REPLACE(TO_CHAR(order_total, 'FM999,999,999,999,990.00'), ',', '#'), '.', ','), '#', '.') AS order_total,
    quantidade_payments,
    REPLACE(REPLACE(REPLACE(TO_CHAR(payment_amount, 'FM999,999,999,999,990.00'), ',', '#'), '.', ','), '#', '.') AS payment_amount
FROM resumo_com_total
ORDER BY CASE
    WHEN order_status = 'paid' THEN 1
    WHEN order_status = 'confirmed' THEN 2
    WHEN order_status = 'cancelled' THEN 3
    WHEN order_status = 'draft' THEN 4
    WHEN order_status = 'TOTAL' THEN 5
    ELSE 6
END;
