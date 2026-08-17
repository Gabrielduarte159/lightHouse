WITH payments_repetidos AS (
    SELECT
        o.id AS order_id,
        o.total AS order_total,
        ARRAY_AGG(p.status ORDER BY p.status) AS payment_status,
        SUM(p.amount) AS payment_amount_total
    FROM orders o
    JOIN payments p ON p.order_id = o.id
    GROUP BY o.id, o.total
    HAVING COUNT(p.id) = 2
)
SELECT
    payment_status[1] AS payment_status_1,
    payment_status[2] AS payment_status_2,
    COUNT(*) AS quantidade_orders,
    SUM(order_total) AS order_total,
    SUM(payment_amount_total) AS payment_amount_total,
    COUNT(*) FILTER (WHERE order_total = payment_amount_total) AS quantidade_valor_igual,
    COUNT(*) FILTER (WHERE order_total <> payment_amount_total) AS quantidade_valor_diferente
FROM payments_repetidos
GROUP BY payment_status[1], payment_status[2]
ORDER BY quantidade_orders DESC;
