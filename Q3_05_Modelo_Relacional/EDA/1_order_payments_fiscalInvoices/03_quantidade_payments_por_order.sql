SELECT
    quantidade_payments,
    COUNT(*) AS quantidade_orders
FROM ( 
    SELECT
        order_id,
        COUNT(*) AS quantidade_payments
    FROM payments
    GROUP BY order_id
) AS payments_por_order
GROUP BY quantidade_payments
ORDER BY quantidade_payments;
