SELECT
    customer_id,
    ROUND(SUM(receita_liquida_item), 2) AS receita_liquida,
    ROUND(SUM(custo_total_item), 2) AS custo_estimado,
    ROUND(SUM(margem_bruta_estimada), 2) AS margem_bruta_estimada
FROM vendas_item_margem
GROUP BY customer_id
ORDER BY margem_bruta_estimada DESC;