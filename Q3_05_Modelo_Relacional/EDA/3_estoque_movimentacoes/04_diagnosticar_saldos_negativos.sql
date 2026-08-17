WITH estoque_acumulado AS (
    SELECT
        id,
        product_variant_id,
        location_id,
        occurred_at,
        quantity,
        SUM(quantity) OVER (
            PARTITION BY
                product_variant_id,
                location_id
            ORDER BY
                occurred_at,
                id
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS saldo_acumulado
    FROM stock_movements
),

combinacoes_negativas AS (
    SELECT DISTINCT
        product_variant_id,
        location_id
    FROM estoque_acumulado
    WHERE saldo_acumulado < 0
),

estoque_inicial AS (
    SELECT DISTINCT
        product_variant_id,
        location_id
    FROM stock_movements
    WHERE movement_type = 'purchase_in'
      AND reference_table IS NULL
      AND reference_id IS NULL
      AND occurred_at = TIMESTAMP '2020-01-01 00:00:00'
)

SELECT
    COUNT(*) AS combinacoes_negativas,
    COUNT(*) FILTER (
        WHERE estoque_inicial.product_variant_id IS NOT NULL
    ) AS com_estoque_inicial,
    COUNT(*) FILTER (
        WHERE estoque_inicial.product_variant_id IS NULL
    ) AS sem_estoque_inicial
FROM combinacoes_negativas
LEFT JOIN estoque_inicial
    ON estoque_inicial.product_variant_id =
       combinacoes_negativas.product_variant_id
   AND estoque_inicial.location_id =
       combinacoes_negativas.location_id;
