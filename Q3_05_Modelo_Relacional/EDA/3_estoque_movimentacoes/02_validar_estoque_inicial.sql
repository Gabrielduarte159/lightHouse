SELECT
    movement_type,
    occurred_at,
    COUNT(*) AS quantidade_movimentos,
    SUM(quantity) AS quantidade_total
FROM stock_movements
WHERE reference_table IS NULL
  AND reference_id IS NULL
GROUP BY
    movement_type,
    occurred_at
ORDER BY
    occurred_at,
    movement_type;
