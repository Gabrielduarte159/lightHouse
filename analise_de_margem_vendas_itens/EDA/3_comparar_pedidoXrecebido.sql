SELECT
    purchase_orders.id
        AS purchase_order_id,

    purchase_orders.status,

    products.name
        AS produto,

    products.unit_of_measure,

    purchase_order_items.quantity_ordered,

    goods_receipt_items.quantity_received

FROM purchase_order_items

INNER JOIN purchase_orders
    ON purchase_orders.id
        = purchase_order_items.purchase_order_id

INNER JOIN product_variants
    ON product_variants.id
        = purchase_order_items.product_variant_id

INNER JOIN products
    ON products.id
        = product_variants.product_id

LEFT JOIN goods_receipt_items
    ON goods_receipt_items.purchase_order_item_id
        = purchase_order_items.id;