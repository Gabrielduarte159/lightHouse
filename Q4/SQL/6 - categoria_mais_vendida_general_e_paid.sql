WITH base_compras AS (
    SELECT
        orders.id AS order_id,
        orders.customer_id,
        orders.status,
        orders.total,
        products.category_id,
        categories.name AS categoria,
        order_items.quantity,
        order_items.unit_price
    FROM orders

    INNER JOIN order_items
        ON order_items.order_id = orders.id

    INNER JOIN product_variants
        ON product_variants.id = order_items.product_variant_id

    INNER JOIN products
        ON products.id = product_variants.product_id

    INNER JOIN categories
        ON categories.id = products.category_id
),

metricas_geral AS (
    SELECT
        customer_id,
        SUM(total) / COUNT(DISTINCT order_id) AS ticket_medio
    FROM (
        SELECT DISTINCT
            order_id,
            customer_id,
            total
        FROM base_compras
    ) AS orders_clientes

    GROUP BY customer_id

    HAVING customer_id IN (
        SELECT customer_id
        FROM base_compras
        GROUP BY customer_id
        HAVING COUNT(DISTINCT category_id) >= 13
    )
),

top10_geral AS (
    SELECT customer_id
    FROM metricas_geral
    ORDER BY ticket_medio DESC, customer_id
    LIMIT 10
),

metricas_paid AS (
    SELECT
        customer_id,
        SUM(total) / COUNT(DISTINCT order_id) AS ticket_medio
    FROM (
        SELECT DISTINCT
            order_id,
            customer_id,
            total
        FROM base_compras
        WHERE status = 'paid'
    ) AS orders_clientes

    GROUP BY customer_id

    HAVING customer_id IN (
        SELECT customer_id
        FROM base_compras
        WHERE status = 'paid'
        GROUP BY customer_id
        HAVING COUNT(DISTINCT category_id) >= 13
    )
),

top10_paid AS (
    SELECT customer_id
    FROM metricas_paid
    ORDER BY ticket_medio DESC, customer_id
    LIMIT 10
),

categorias_geral AS (
    SELECT
        category_id,
        categoria,
        SUM(quantity) AS quantidade_top10_geral,
        ROUND(SUM(quantity * unit_price), 2) AS valor_top10_geral
    FROM base_compras

    WHERE customer_id IN (
        SELECT customer_id
        FROM top10_geral
    )

    GROUP BY category_id, categoria
),

categorias_paid AS (
    SELECT
        category_id,
        categoria,
        SUM(quantity) AS quantidade_top10_apenas_paid,
        ROUND(SUM(quantity * unit_price), 2) AS valor_top10_apenas_paid
    FROM base_compras

    WHERE
        status = 'paid'
        AND customer_id IN (
            SELECT customer_id
            FROM top10_paid
        )

    GROUP BY category_id, categoria
)

SELECT
    COALESCE(geral.category_id, paid.category_id) AS categoria_id,

    COALESCE(geral.categoria, paid.categoria)
        AS nome_categoria,

    COALESCE(geral.quantidade_top10_geral, 0)
        AS "Top10_clientes_contando_geral",

    COALESCE(paid.quantidade_top10_apenas_paid, 0)
        AS "Top10_clientes_contando_apenas_paid",

    COALESCE(geral.valor_top10_geral, 0)
        AS valor_top10_geral,

    COALESCE(paid.valor_top10_apenas_paid, 0)
        AS valor_top10_apenas_paid

FROM categorias_geral AS geral

FULL OUTER JOIN categorias_paid AS paid
    ON paid.category_id = geral.category_id

ORDER BY
    "Top10_clientes_contando_geral" DESC;