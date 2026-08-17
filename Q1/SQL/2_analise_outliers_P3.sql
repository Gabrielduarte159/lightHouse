WITH quartis AS (
    SELECT
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY total) AS q1,
        PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY total) AS mediana,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY total) AS q3
    FROM orders
),

limites AS (
    SELECT
        q1,
        mediana,
        q3,
        q3 - q1 AS iqr,
        q1 - 1.5 * (q3 - q1) AS limite_inferior,
        q3 + 1.5 * (q3 - q1) AS limite_superior
    FROM quartis
),

analise_outliers AS (
    SELECT
        MIN(orders.total) AS menor_total,

        AVG(orders.total) AS media_total,

        AVG(orders.total) FILTER (
            WHERE orders.total >= limites.limite_inferior
              AND orders.total <= limites.limite_superior
        ) AS media_sem_outliers,

        MAX(orders.total) AS maior_total,

        COUNT(*) FILTER (
            WHERE orders.total < limites.limite_inferior
               OR orders.total > limites.limite_superior
        ) AS quantidade_outliers,

        COUNT(*) FILTER (
            WHERE orders.total < limites.limite_inferior
        ) AS outliers_inferiores,

        COUNT(*) FILTER (
            WHERE orders.total > limites.limite_superior
        ) AS outliers_superiores,

        MIN(orders.total) FILTER (
            WHERE orders.total < limites.limite_inferior
               OR orders.total > limites.limite_superior
        ) AS menor_outlier,

        MAX(orders.total) FILTER (
            WHERE orders.total < limites.limite_inferior
               OR orders.total > limites.limite_superior
        ) AS maior_outlier

    FROM orders
    CROSS JOIN limites
)

SELECT
    ROUND(analise_outliers.menor_total, 2) AS menor_total,

    ROUND(limites.q1::numeric, 2) AS q1,
    ROUND(limites.mediana::numeric, 2) AS mediana,

    ROUND(analise_outliers.media_total, 2) AS media_total,
    ROUND(analise_outliers.media_sem_outliers, 2) AS media_sem_outliers,

    ROUND(
        (analise_outliers.media_total - limites.mediana)::numeric,
        2
    ) AS diferenca_media_mediana,

    ROUND(
        analise_outliers.media_total
        - analise_outliers.media_sem_outliers,
        2
    ) AS impacto_outliers_na_media,

    ROUND(limites.q3::numeric, 2) AS q3,
    ROUND(limites.iqr::numeric, 2) AS iqr,

    ROUND(analise_outliers.maior_total, 2) AS maior_total,

    ROUND(limites.limite_inferior::numeric, 2) AS limite_inferior,
    ROUND(limites.limite_superior::numeric, 2) AS limite_superior,

    analise_outliers.quantidade_outliers,
    analise_outliers.outliers_inferiores,
    analise_outliers.outliers_superiores,

    ROUND(analise_outliers.menor_outlier, 2) AS menor_outlier,
    ROUND(analise_outliers.maior_outlier, 2) AS maior_outlier

FROM limites
CROSS JOIN analise_outliers;