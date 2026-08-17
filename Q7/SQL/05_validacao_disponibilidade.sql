WITH produtos_recomendaveis AS (
    SELECT
        product_variants.product_id
    FROM product_variants
    GROUP BY product_variants.product_id
    HAVING BOOL_OR(product_variants.is_active = TRUE)
),

order_items_enriquecidos AS (
    SELECT
        order_items.id AS order_item_id,
        order_items.order_id,
        orders.customer_id,
        order_items.product_variant_id,
        product_variants.product_id
    FROM order_items
    LEFT JOIN orders
        ON orders.id = order_items.order_id
    LEFT JOIN product_variants
        ON product_variants.id = order_items.product_variant_id
)

SELECT
    COUNT(*) AS order_items_total,
    COUNT(DISTINCT order_item_id) AS order_items_distintos,
    COUNT(*) FILTER (
        WHERE order_id IS NULL
           OR customer_id IS NULL
           OR product_variant_id IS NULL
           OR product_id IS NULL
    ) AS order_items_com_relacao_incompleta,
    COUNT(*) FILTER (
        WHERE product_id IN (
            SELECT product_id
            FROM produtos_recomendaveis
        )
    ) AS order_items_em_produtos_recomendaveis,
    COUNT(*) FILTER (
        WHERE product_id NOT IN (
            SELECT product_id
            FROM produtos_recomendaveis
        )
    ) AS order_items_fora_dos_produtos_recomendaveis
FROM order_items_enriquecidos;
