SELECT
    COUNT(*) AS quantidade_orders,
    COUNT(*) FILTER (WHERE status = 'draft') AS quantidade_draft,
    COUNT(*) FILTER (WHERE status <> 'draft') AS quantidade_nao_draft,
    (SELECT COUNT(DISTINCT order_id) FROM payments) AS quantidade_order_id_payments,
    (
        SELECT COUNT(DISTINCT o.id)
        FROM orders o
        JOIN payments p ON p.order_id = o.id
        WHERE o.status = 'draft'
    ) AS quantidade_draft_com_payment
FROM orders;
