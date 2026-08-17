SELECT
    COUNT(*) AS linhas_orders,

    COUNT(DISTINCT id) AS ids_distintos,
    COUNT(DISTINCT order_number) AS order_number_distintos,

    COUNT(*) FILTER (
        WHERE total <> subtotal - discount_amount
    ) AS pedidos_com_total_inconsistente,

    COUNT(*) FILTER (
        WHERE subtotal < 0
    ) AS subtotal_negativo,

    COUNT(*) FILTER (
        WHERE discount_amount < 0
    ) AS desconto_negativo,
    
    COUNT(*) FILTER (
        WHERE total < 0
    ) AS total_negativo
FROM orders;