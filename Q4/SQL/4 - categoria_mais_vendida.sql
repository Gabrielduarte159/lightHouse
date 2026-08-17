WITH metricas_clientes AS (

    SELECT
        orders.customer_id,
        ROUND(SUM(orders.total), 2) AS faturamento_total,
        COUNT(orders.id) AS frequencia,
        ROUND(SUM(orders.total) / COUNT(orders.id), 2) AS ticket_medio

    FROM orders

    GROUP BY
        orders.customer_id
),

diversidade_clientes AS (

    SELECT
        orders_cliente.customer_id,
        COUNT(DISTINCT produtos.category_id) AS diversidade_categorias

    FROM orders AS orders_cliente

    INNER JOIN order_items AS itens
        ON itens.order_id = orders_cliente.id

    INNER JOIN product_variants AS variantes
        ON variantes.id = itens.product_variant_id

    INNER JOIN products AS produtos
        ON produtos.id = variantes.product_id

    GROUP BY
        orders_cliente.customer_id

    HAVING
        COUNT(DISTINCT produtos.category_id) >= 13
),

top_10_clientes AS (

    SELECT
        metricas.customer_id,
        metricas.faturamento_total,
        metricas.frequencia,
        metricas.ticket_medio,
        diversidade.diversidade_categorias

    FROM metricas_clientes AS metricas

    INNER JOIN diversidade_clientes AS diversidade
        ON diversidade.customer_id = metricas.customer_id

    ORDER BY
        metricas.ticket_medio DESC,
        metricas.customer_id ASC

    LIMIT 10
),

categorias_top_10 AS (

    SELECT
        produtos.category_id,
        categorias.name AS categoria,
        SUM(itens.quantity) AS quantidade_total_itens,
        ROUND( SUM(itens.quantity * itens.unit_price), 2) AS valor_total_vendido
    FROM top_10_clientes

    INNER JOIN orders AS orders_cliente
        ON orders_cliente.customer_id = top_10_clientes.customer_id

    INNER JOIN order_items AS itens
        ON itens.order_id = orders_cliente.id

    INNER JOIN product_variants AS variantes
        ON variantes.id = itens.product_variant_id

    INNER JOIN products AS produtos
        ON produtos.id = variantes.product_id

    INNER JOIN categories AS categorias
        ON categorias.id = produtos.category_id

    GROUP BY
        produtos.category_id,
        categorias.name
)

SELECT
    category_id,
    categoria,
    quantidade_total_itens,
    valor_total_vendido
FROM categorias_top_10

ORDER BY
    quantidade_total_itens DESC

LIMIT 1;