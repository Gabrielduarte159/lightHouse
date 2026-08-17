SELECT
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS customer_id_nulos,
    COUNT(*) FILTER (WHERE salesperson_id IS NULL) AS salesperson_id_nulos,
    COUNT(*) FILTER (WHERE location_id IS NULL) AS location_id_nulos,
    COUNT(*) FILTER (WHERE subtotal IS NULL) AS subtotal_nulos,
    COUNT(*) FILTER (WHERE discount_amount IS NULL) AS discount_amount_nulos,
    COUNT(*) FILTER (WHERE total IS NULL) AS total_nulos,
    COUNT(*) FILTER (WHERE placed_at IS NULL) AS placed_at_nulos,
    COUNT(*) FILTER (WHERE created_at IS NULL) AS created_at_nulos
FROM orders;