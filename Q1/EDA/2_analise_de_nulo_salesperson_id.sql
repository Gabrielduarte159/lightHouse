SELECT
    channel,
    COUNT(*) AS pedidos,
    COUNT(*) FILTER (WHERE salesperson_id IS NULL) AS sem_vendedor
FROM orders
GROUP BY channel
ORDER BY channel;



