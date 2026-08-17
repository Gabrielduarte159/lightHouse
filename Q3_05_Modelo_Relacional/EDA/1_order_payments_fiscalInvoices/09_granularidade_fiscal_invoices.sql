-- Quantidade de notas e quantidade de orders distintas
SELECT
    COUNT(*) AS quantidade_fiscal_invoices,
    COUNT(DISTINCT order_id) AS quantidade_orders
FROM fiscal_invoices;

-- Verifica se uma mesma order possui mais de uma fiscal invoice
SELECT
    order_id,
    COUNT(*) AS quantidade_fiscal_invoices
FROM fiscal_invoices
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY quantidade_fiscal_invoices DESC;
