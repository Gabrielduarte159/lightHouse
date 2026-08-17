WITH vendas_por_dia_nao_draft AS (
    SELECT
        placed_at::date AS data,
        SUM(total) AS valor_vendas
    FROM orders
    WHERE LOWER(channel) = 'pos'
      AND status <> 'draft'
    GROUP BY placed_at::date
),

vendas_por_dia_paid AS (
    SELECT
        placed_at::date AS data,
        SUM(total) AS valor_vendas
    FROM orders
    WHERE LOWER(channel) = 'pos'
      AND status = 'paid'
    GROUP BY placed_at::date
),

cenarios AS (
    SELECT
        'POS - não-draft' AS cenario,
        calendario.data,
        calendario.numero_dia_semana,
        calendario.dia_semana,
        COALESCE(vendas.valor_vendas, 0) AS valor_vendas
    FROM dim_calendario AS calendario
    LEFT JOIN vendas_por_dia_nao_draft AS vendas
        ON vendas.data = calendario.data

    UNION ALL

    SELECT
        'POS - paid' AS cenario,
        calendario.data,
        calendario.numero_dia_semana,
        calendario.dia_semana,
        COALESCE(vendas.valor_vendas, 0) AS valor_vendas
    FROM dim_calendario AS calendario
    LEFT JOIN vendas_por_dia_paid AS vendas
        ON vendas.data = calendario.data
),

quartis AS (
    SELECT
        cenario,
        PERCENTILE_CONT(0.25) WITHIN GROUP (
            ORDER BY valor_vendas
        ) AS q1,
        PERCENTILE_CONT(0.75) WITHIN GROUP (
            ORDER BY valor_vendas
        ) AS q3
    FROM cenarios
    GROUP BY cenario
),

limites AS (
    SELECT
        cenario,
        q1 - 1.5 * (q3 - q1) AS limite_inferior,
        q3 + 1.5 * (q3 - q1) AS limite_superior
    FROM quartis
),

vendas_classificadas AS (
    SELECT
        cenarios.cenario,
        cenarios.data,
        cenarios.numero_dia_semana,
        cenarios.dia_semana,
        cenarios.valor_vendas,
        CASE
            WHEN cenarios.valor_vendas < limites.limite_inferior
              OR cenarios.valor_vendas > limites.limite_superior
                THEN TRUE
            ELSE FALSE
        END AS outlier
    FROM cenarios
    INNER JOIN limites
        ON limites.cenario = cenarios.cenario
)

SELECT
    cenario,
    dia_semana,
    COUNT(*) AS quantidade_dias,
    COUNT(*) FILTER (
        WHERE valor_vendas = 0
    ) AS dias_sem_venda,
    COUNT(*) FILTER (
        WHERE outlier = TRUE
    ) AS quantidade_outliers,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE outlier = TRUE
        ) / COUNT(*),
        2
    ) AS percentual_outliers,
    AVG(valor_vendas) AS media_com_outliers,
    PERCENTILE_CONT(0.5) WITHIN GROUP (
        ORDER BY valor_vendas
    ) AS mediana_com_outliers,
    AVG(valor_vendas) FILTER (
        WHERE outlier = FALSE
    ) AS media_sem_outliers,
    PERCENTILE_CONT(0.5) WITHIN GROUP (
        ORDER BY valor_vendas
    ) FILTER (
        WHERE outlier = FALSE
    ) AS mediana_sem_outliers,
    AVG(valor_vendas)
        - AVG(valor_vendas) FILTER (
            WHERE outlier = FALSE
        ) AS impacto_outliers_na_media
FROM vendas_classificadas
GROUP BY
    cenario,
    numero_dia_semana,
    dia_semana
ORDER BY
    cenario,
    numero_dia_semana;
