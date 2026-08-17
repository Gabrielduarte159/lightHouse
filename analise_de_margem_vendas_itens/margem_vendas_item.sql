CREATE OR REPLACE VIEW vendas_item_margem AS
SELECT
    orders.id AS order_id,
    orders.customer_id,
    orders.channel,
    orders.status,
    orders.placed_at,

    order_items.id AS order_item_id,
    order_items.product_variant_id,
    product_variants.product_id,

    order_items.quantity,
    order_items.unit_price,
    order_items.line_total,

    orders.subtotal,
    orders.discount_amount,
    orders.total,

    product_variants.cost_price,

    CASE
        WHEN orders.subtotal > 0 THEN
            order_items.line_total
            * (orders.discount_amount / orders.subtotal)
        ELSE 0
    END AS desconto_rateado_item,

    CASE
        WHEN orders.subtotal > 0 THEN
            order_items.line_total
            - (
                order_items.line_total
                * (orders.discount_amount / orders.subtotal)
            )
        ELSE order_items.line_total
    END AS receita_liquida_item,

    order_items.quantity
    * product_variants.cost_price
    AS custo_total_item,

    CASE
        WHEN orders.subtotal > 0 THEN
            (
                order_items.line_total
                - (
                    order_items.line_total
                    * (orders.discount_amount / orders.subtotal)
                )
            )
            - (
                order_items.quantity
                * product_variants.cost_price
            )
        ELSE
            order_items.line_total
            - (
                order_items.quantity
                * product_variants.cost_price
            )
    END AS margem_bruta_estimada

FROM orders
JOIN order_items
    ON order_items.order_id = orders.id
JOIN product_variants
    ON product_variants.id = order_items.product_variant_id

WHERE orders.status = 'paid';