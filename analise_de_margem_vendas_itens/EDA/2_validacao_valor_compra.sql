SELECT
    COUNT(*) AS quantidade_itens,

    COUNT(*) FILTER (
        WHERE ROUND(
            quantity_ordered * unit_cost,
            2
        ) = ROUND(line_total, 2)
    ) AS valores_iguais,

    COUNT(*) FILTER (
        WHERE ROUND(
            quantity_ordered * unit_cost,
            2
        ) <> ROUND(line_total, 2)
    ) AS valores_diferentes

FROM purchase_order_items;