SELECT
    id,
    product_variant_id,
    location_id,
    movement_type,
    quantity,
    reference_table,
    reference_id,
    occurred_at,

    CASE
        WHEN movement_type = 'purchase_in'
            AND reference_table IS NULL
            AND reference_id IS NULL
            AND occurred_at = TIMESTAMP '2020-01-01 00:00:00'
        THEN 'estoque_inicial'

        WHEN movement_type = 'purchase_in'
            AND reference_table = 'goods_receipts'
        THEN 'entrada_compra'

        WHEN movement_type = 'sale_out'
            AND reference_table = 'orders'
        THEN 'saida_venda'

        WHEN movement_type = 'return_in'
            AND reference_table = 'returns'
        THEN 'entrada_devolucao'

        WHEN movement_type = 'return_out'
            AND reference_table = 'returns'
        THEN 'saida_devolucao'

        ELSE movement_type
    END AS tipo_movimento

FROM stock_movements
ORDER BY occurred_at, id;
