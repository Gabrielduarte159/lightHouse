SELECT 'orders' AS tabela, status, COUNT(*) AS quantidade
FROM orders
GROUP BY status
UNION ALL
SELECT 'payments' AS tabela, status, COUNT(*) AS quantidade
FROM payments
GROUP BY status
ORDER BY tabela, quantidade DESC;
