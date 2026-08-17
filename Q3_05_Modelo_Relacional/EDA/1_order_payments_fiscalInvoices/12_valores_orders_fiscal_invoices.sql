-- Comparação geral das orders paid com suas notas fiscais
SELECT
    COUNT(*) AS quantidade_orders,
    SUM(o.total) AS total_orders,
    SUM(f.total_amount) AS total_fiscal_invoices,
    SUM(o.total) - SUM(f.total_amount) AS diferenca
FROM orders o
INNER JOIN fiscal_invoices f
    ON f.order_id = o.id
WHERE o.status = 'paid';

-- A mesma comparação separada pelo status da nota fiscal
SELECT
    f.status AS fiscal_invoice_status,
    COUNT(*) AS quantidade_orders,
    SUM(o.total) AS total_orders,
    SUM(f.total_amount) AS total_fiscal_invoices,
    SUM(o.total) - SUM(f.total_amount) AS diferenca
FROM orders o
INNER JOIN fiscal_invoices f
    ON f.order_id = o.id
WHERE o.status = 'paid'
GROUP BY f.status
ORDER BY quantidade_orders DESC;
