SELECT
    orders_cliente.customer_id,
    COUNT( DISTINCT produtos.category_id ) AS diversidade_categorias
FROM orders AS orders_cliente

INNER JOIN order_items AS itens
    ON itens.order_id = orders_cliente.id

INNER JOIN product_variants AS variantes
    ON variantes.id = itens.product_variant_id

INNER JOIN products AS produtos
    ON produtos.id = variantes.product_id

GROUP BY
    orders_cliente.customer_id

ORDER BY
    diversidade_categorias DESC,
    orders_cliente.customer_id ASC;