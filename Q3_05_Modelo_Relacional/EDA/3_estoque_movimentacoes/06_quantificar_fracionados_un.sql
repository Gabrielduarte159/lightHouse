SELECT
    COUNT(*) AS recebimentos_un,
    COUNT(*) FILTER (
        WHERE goods_receipt_items.quantity_received
              <> TRUNC(goods_receipt_items.quantity_received)
    ) AS recebimentos_un_fracionados,
    ROUND(
        COUNT(*) FILTER (
            WHERE goods_receipt_items.quantity_received
                  <> TRUNC(goods_receipt_items.quantity_received)
        ) * 100.0 / COUNT(*),
        2
    ) AS percentual_fracionado
FROM goods_receipt_items
JOIN purchase_order_items
    ON purchase_order_items.id =
       goods_receipt_items.purchase_order_item_id
JOIN product_variants
    ON product_variants.id =
       purchase_order_items.product_variant_id
JOIN products
    ON products.id = product_variants.product_id
WHERE products.unit_of_measure = 'UN';
