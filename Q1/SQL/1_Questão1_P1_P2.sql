SELECT
    COUNT(*) AS quant_linhas_orders,
    MIN(created_at) AS data_minima_created_at,
    MAX(created_at) AS data_maxima_created_at,
    ROUND(MIN(total), 2) AS valor_minimo,
    ROUND(MAX(total), 2) AS valor_maximo,
    ROUND(AVG(total), 2) AS valor_medio
FROM orders;