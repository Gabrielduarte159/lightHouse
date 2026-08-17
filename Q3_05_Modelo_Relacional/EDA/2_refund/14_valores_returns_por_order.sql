SELECT
    r.order_id,
    MAX(o.status) AS order_status,
    MAX(o.total) AS order_total,
    COUNT(*) AS quantidade_returns,
    SUM(r.total_refund_amount) AS total_refund_amount,
    MAX(o.total) - SUM(r.total_refund_amount) AS diferenca
FROM returns r
INNER JOIN orders o
    ON o.id = r.order_id
WHERE o.status <> 'draft'
GROUP BY r.order_id
ORDER BY r.order_id;
