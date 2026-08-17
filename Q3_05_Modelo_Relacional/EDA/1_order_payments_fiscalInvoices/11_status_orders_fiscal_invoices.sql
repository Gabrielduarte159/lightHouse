SELECT
    o.status AS order_status,
    f.status AS fiscal_invoice_status,
    COUNT(*) AS quantidade_fiscal_invoices,
    COUNT(DISTINCT o.id) AS quantidade_orders
FROM fiscal_invoices f
INNER JOIN orders o
    ON o.id = f.order_id
WHERE o.status <> 'draft'
GROUP BY
    o.status,
    f.status
ORDER BY
    o.status,
    f.status;
