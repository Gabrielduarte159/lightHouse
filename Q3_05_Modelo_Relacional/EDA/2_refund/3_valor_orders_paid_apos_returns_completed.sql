WITH returns_completed_por_order AS (
    SELECT
        r.order_id,
        SUM(r.total_refund_amount) AS valor_retornado
    FROM returns r
    WHERE r.status = 'completed'
    GROUP BY r.order_id
)

SELECT
    COUNT(*) AS quantidade_orders_paid,
    SUM(o.total) AS valor_orders_paid,
    SUM(
        COALESCE(
            returns_completed_por_order.valor_retornado,
            0
        )
    ) AS valor_retornado,
    SUM(o.total)
        - SUM(
            COALESCE(
                returns_completed_por_order.valor_retornado,
                0
            )
        ) AS valor_orders_apos_returns
FROM orders o

LEFT JOIN returns_completed_por_order
    ON returns_completed_por_order.order_id = o.id

WHERE o.status = 'paid';
