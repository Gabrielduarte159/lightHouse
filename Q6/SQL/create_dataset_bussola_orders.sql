CREATE OR REPLACE VIEW q6_bussola_orders AS

SELECT
    products.id AS product_id,
    products.name AS product_name,

    product_variants.id AS product_variant_id,

    order_items.id AS order_item_id,
    order_items.order_id,
    order_items.quantity,

    orders.status AS order_status,
    orders.channel,
    orders.placed_at,

    orders.placed_at::date AS data_venda

FROM products

INNER JOIN product_variants
    ON product_variants.product_id = products.id

INNER JOIN order_items
    ON order_items.product_variant_id = product_variants.id

INNER JOIN orders
    ON orders.id = order_items.order_id

WHERE products.name = 'Bússola de Bordo 702';