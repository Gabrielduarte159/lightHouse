SELECT
    stock_movements.id AS movement_id,
    stock_movements.product_variant_id,
    products.name AS produto,
    products.unit_of_measure,
    stock_movements.location_id,
    stock_movements.quantity AS quantidade_movimento,
    stock_movements.reference_id AS goods_receipt_id,
    goods_receipts.purchase_order_id,
    goods_receipts.received_at,
    goods_receipt_items.id AS goods_receipt_item_id,
    goods_receipt_items.quantity_received,
    purchase_order_items.id AS purchase_order_item_id,
    purchase_order_items.quantity_ordered,
    purchase_orders.status AS purchase_order_status
FROM stock_movements
JOIN goods_receipts
    ON goods_receipts.id = stock_movements.reference_id
JOIN goods_receipt_items
    ON goods_receipt_items.goods_receipt_id =
       goods_receipts.id
JOIN purchase_order_items
    ON purchase_order_items.id =
       goods_receipt_items.purchase_order_item_id
   AND purchase_order_items.product_variant_id =
       stock_movements.product_variant_id
JOIN purchase_orders
    ON purchase_orders.id =
       purchase_order_items.purchase_order_id
JOIN product_variants
    ON product_variants.id =
       purchase_order_items.product_variant_id
JOIN products
    ON products.id = product_variants.product_id
WHERE stock_movements.movement_type = 'purchase_in'
  AND stock_movements.reference_table = 'goods_receipts'
  AND stock_movements.quantity
      <> TRUNC(stock_movements.quantity)
ORDER BY stock_movements.occurred_at;
