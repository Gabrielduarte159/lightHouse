WITH valores_return_items AS (
    SELECT
        ri.return_id,
        SUM(
            COALESCE(ri.quantity, 0)
            * COALESCE(ri.unit_refund_amount, 0)
        ) AS valor_calculado_itens,
        COUNT(*) FILTER (
            WHERE ri.exchange_variant_id IS NOT NULL
        ) AS itens_exchange
    FROM return_items ri
    GROUP BY ri.return_id
)

SELECT
    COUNT(*) AS quantidade_returns_completed,
    SUM(r.total_refund_amount) AS valor_returns,
    SUM(valores_return_items.valor_calculado_itens) AS valor_calculado_itens,
    SUM(r.total_refund_amount)
        - SUM(valores_return_items.valor_calculado_itens)
        AS diferenca_total,
    SUM(valores_return_items.itens_exchange) AS quantidade_itens_exchange,
    COUNT(*) FILTER (
        WHERE r.total_refund_amount
            <> valores_return_items.valor_calculado_itens
    ) AS returns_com_diferenca
FROM returns r

INNER JOIN valores_return_items
    ON valores_return_items.return_id = r.id

WHERE r.status = 'completed';
