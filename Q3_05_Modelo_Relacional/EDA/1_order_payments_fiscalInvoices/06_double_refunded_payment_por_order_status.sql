WITH payments_refunded_refunded AS (
    SELECT order_id
    FROM payments
    GROUP BY order_id
    HAVING COUNT(*) = 2
       AND COUNT(*) FILTER (WHERE status = 'refunded') = 2
)
SELECT
    o.status AS order_status,
    COUNT(*) AS quantidade_orders
FROM payments_refunded_refunded p
JOIN orders o ON o.id = p.order_id
GROUP BY o.status
ORDER BY quantidade_orders DESC;
