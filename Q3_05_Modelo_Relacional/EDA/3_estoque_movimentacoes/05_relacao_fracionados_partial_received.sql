SELECT
    purchase_orders.status,
    COUNT(*) AS quantidade_casos
FROM goods_receipt_items
JOIN purchase_order_items
    ON purchase_order_items.id =
       goods_receipt_items.purchase_order_item_id
JOIN purchase_orders
    ON purchase_orders.id =
       purchase_order_items.purchase_order_id
WHERE goods_receipt_items.quantity_received
      <> TRUNC(goods_receipt_items.quantity_received)
GROUP BY purchase_orders.status
ORDER BY quantidade_casos DESC;


SELECT
    COUNT(*) AS total_partially_received,
    COUNT(*) FILTER (
        WHERE goods_receipt_items.quantity_received
              <> TRUNC(goods_receipt_items.quantity_received)
    ) AS fracionados,
    COUNT(*) FILTER (
        WHERE goods_receipt_items.quantity_received
              = TRUNC(goods_receipt_items.quantity_received)
    ) AS inteiros
FROM goods_receipt_items
JOIN purchase_order_items
    ON purchase_order_items.id =
       goods_receipt_items.purchase_order_item_id
JOIN purchase_orders
    ON purchase_orders.id =
       purchase_order_items.purchase_order_id
WHERE purchase_orders.status = 'partially_received';
