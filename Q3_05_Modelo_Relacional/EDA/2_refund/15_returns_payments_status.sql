-- Cruzamento exploratório para entender se o status do return
-- possui correspondência com o status financeiro em payments.
WITH payments_por_order AS (
    SELECT
        order_id,
        STRING_AGG(DISTINCT status, ', ' ORDER BY status) AS payment_status,
        SUM(amount) AS payment_total
    FROM payments
    GROUP BY order_id
)
SELECT
    r.status AS return_status,
    p.payment_status,
    COUNT(DISTINCT r.order_id) AS quantidade_orders,
    SUM(r.total_refund_amount) AS total_refund_amount
FROM returns r
INNER JOIN orders o
    ON o.id = r.order_id
LEFT JOIN payments_por_order p
    ON p.order_id = r.order_id
WHERE o.status <> 'draft'
GROUP BY
    r.status,
    p.payment_status
ORDER BY
    r.status,
    quantidade_orders DESC;
