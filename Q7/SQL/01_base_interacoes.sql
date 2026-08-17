SELECT
    order_items.id AS order_item_id,
    order_items.order_id,
    orders.customer_id,
    orders.status AS order_status,
    orders.channel AS order_channel,
    order_items.product_variant_id,
    product_variants.product_id,
    products.name AS product_name
FROM order_items
INNER JOIN orders
    ON orders.id = order_items.order_id
INNER JOIN product_variants
    ON product_variants.id = order_items.product_variant_id
INNER JOIN products
    ON products.id = product_variants.product_id
ORDER BY order_items.id;
