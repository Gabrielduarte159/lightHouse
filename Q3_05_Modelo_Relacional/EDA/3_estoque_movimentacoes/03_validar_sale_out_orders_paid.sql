SELECT
    orders.status,
    COUNT(*) AS quantidade_sale_out,
    SUM(stock_movements.quantity) AS quantidade_total,
    COUNT(*) FILTER (
        WHERE fiscal_invoices.id IS NOT NULL
    ) AS com_nota_fiscal,
    COUNT(*) FILTER (
        WHERE fiscal_invoices.id IS NULL
    ) AS sem_nota_fiscal
FROM stock_movements
JOIN orders
    ON orders.id = stock_movements.reference_id
LEFT JOIN fiscal_invoices
    ON fiscal_invoices.order_id = orders.id
WHERE stock_movements.movement_type = 'sale_out'
  AND stock_movements.reference_table = 'orders'
GROUP BY orders.status
ORDER BY orders.status;
