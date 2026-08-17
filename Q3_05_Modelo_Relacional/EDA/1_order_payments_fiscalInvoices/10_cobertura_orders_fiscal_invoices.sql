SELECT
    o.status AS order_status,
    COUNT(DISTINCT o.id) AS quantidade_orders,
    COUNT(DISTINCT f.order_id) AS quantidade_orders_com_fiscal_invoice,
    COUNT(DISTINCT o.id) - COUNT(DISTINCT f.order_id)
        AS quantidade_orders_sem_fiscal_invoice
FROM orders o
LEFT JOIN fiscal_invoices f
    ON f.order_id = o.id
WHERE o.status <> 'draft'
GROUP BY o.status
ORDER BY o.status;
