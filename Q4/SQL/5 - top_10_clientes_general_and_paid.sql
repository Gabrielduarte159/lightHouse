WITH diversidade_clientes AS (

    SELECT
        orders.customer_id,
        COUNT(DISTINCT products.category_id) AS diversidade_categorias

    FROM orders

    INNER JOIN order_items
        ON order_items.order_id = orders.id

    INNER JOIN product_variants
        ON product_variants.id = order_items.product_variant_id

    INNER JOIN products
        ON products.id = product_variants.product_id

    GROUP BY
        orders.customer_id

    HAVING
        COUNT(DISTINCT products.category_id) >= 13
),

metricas_todos_status AS (

    SELECT
        orders.customer_id,
        COUNT(orders.id) AS frequencia_todos,
        ROUND(SUM(orders.total), 2) AS faturamento_todos,
        ROUND(
            SUM(orders.total) / COUNT(orders.id),
            2
        ) AS ticket_medio_todos

    FROM orders

    GROUP BY
        orders.customer_id
),

top_10_clientes AS (

    SELECT
        metricas.customer_id,
        metricas.frequencia_todos,
        metricas.faturamento_todos,
        metricas.ticket_medio_todos,
        diversidade.diversidade_categorias

    FROM metricas_todos_status AS metricas

    INNER JOIN diversidade_clientes AS diversidade
        ON diversidade.customer_id = metricas.customer_id

    ORDER BY
        metricas.ticket_medio_todos DESC,
        metricas.customer_id ASC

    LIMIT 10
),

metricas_paid AS (

    SELECT
        orders.customer_id,
        COUNT(orders.id) AS frequencia_paid,
        ROUND(SUM(orders.total), 2) AS faturamento_paid,
        ROUND(
            SUM(orders.total) / COUNT(orders.id),
            2
        ) AS ticket_medio_paid

    FROM orders

    WHERE
        orders.status = 'paid'

    GROUP BY
        orders.customer_id
)

SELECT
    top_10.customer_id,

    COALESCE(
        NULLIF(customers.trade_name, ''),
        customers.legal_name
    ) AS cliente,

    top_10.ticket_medio_todos,
    COALESCE(paid.ticket_medio_paid, 0) AS ticket_medio_paid,

    top_10.faturamento_todos
        AS "Top10clientes_contando_geral",

    COALESCE(paid.faturamento_paid, 0)
        AS "Top10clientes_contando_apenas_paid",

        top_10.diversidade_categorias

FROM top_10_clientes AS top_10

INNER JOIN customers
    ON customers.id = top_10.customer_id

LEFT JOIN metricas_paid AS paid
    ON paid.customer_id = top_10.customer_id

ORDER BY
    COALESCE(paid.ticket_medio_paid, 0) DESC,
    top_10.customer_id ASC;