SELECT
    o.status AS order_status,
    COUNT(*) AS quantidade_returns,
    COUNT(DISTINCT r.order_id) AS quantidade_orders,
    SUM(r.total_refund_amount) AS valor_returns
FROM returns r

INNER JOIN orders o
    ON o.id = r.order_id

WHERE o.status <> 'draft'
  AND r.status = 'completed'

GROUP BY o.status
ORDER BY quantidade_orders DESC;
