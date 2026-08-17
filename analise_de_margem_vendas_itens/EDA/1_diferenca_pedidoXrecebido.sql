SELECT
    purchase_orders.status,
    COUNT(*) AS quantidade_purchase_orders
FROM purchase_orders
GROUP BY
    purchase_orders.status
ORDER BY
    quantidade_purchase_orders DESC;