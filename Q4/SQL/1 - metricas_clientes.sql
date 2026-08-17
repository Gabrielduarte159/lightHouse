SELECT
    orders.customer_id,
    ROUND(SUM(orders.total), 2) AS faturamento_total,
    COUNT(orders.id) AS frequencia,
    ROUND(SUM(orders.total) / COUNT(orders.id), 2) AS ticket_medio
FROM orders
GROUP BY
    orders.customer_id
ORDER BY
    ticket_medio DESC;