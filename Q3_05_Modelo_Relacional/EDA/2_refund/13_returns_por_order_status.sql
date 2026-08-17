SELECT
    o.status AS order_status,
    r.status AS return_status,
    COUNT(*) AS quantidade_returns,
    COUNT(DISTINCT r.order_id) AS quantidade_orders
FROM returns r
INNER JOIN orders o
    ON o.id = r.order_id
WHERE o.status <> 'draft'
GROUP BY
    o.status,
    r.status
ORDER BY quantidade_orders DESC;
