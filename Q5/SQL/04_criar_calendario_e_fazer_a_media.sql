-- QUESTÃO 5
-- Criação da dimensão calendário e análise da média de vendas por dia da semana


-- 1. CRIAÇÃO DA TABELA CALENDÁRIO

CREATE OR REPLACE VIEW dim_calendario AS

WITH intervalo_datas AS (
    SELECT
        MIN(placed_at::date) AS data_minima,
        MAX(placed_at::date) AS data_maxima
    FROM orders
)

SELECT
    data_calendario::date AS data,

    EXTRACT(ISODOW FROM data_calendario)::int AS numero_dia_semana,

    CASE EXTRACT(ISODOW FROM data_calendario)
        WHEN 1 THEN 'Segunda-feira'
        WHEN 2 THEN 'Terça-feira'
        WHEN 3 THEN 'Quarta-feira'
        WHEN 4 THEN 'Quinta-feira'
        WHEN 5 THEN 'Sexta-feira'
        WHEN 6 THEN 'Sábado'
        WHEN 7 THEN 'Domingo'
    END AS dia_semana,

    EXTRACT(DAY FROM data_calendario)::int AS dia,
    EXTRACT(MONTH FROM data_calendario)::int AS mes,
    TO_CHAR(data_calendario, 'YYYY') AS ano

FROM intervalo_datas

CROSS JOIN LATERAL generate_series(
    data_minima,
    data_maxima,
    INTERVAL '1 day'
) AS calendario(data_calendario);


-- 2. MÉDIA DE VENDAS POR DIA DA SEMANA
-- Comparação entre cenário geral e apenas orders com status paid

WITH vendas_por_dia AS (
    SELECT
        placed_at::date AS data,

        COUNT(id) FILTER (
            WHERE status <> 'draft'
        ) AS quantidade_vendas_geral,

        SUM(total) FILTER (
            WHERE status <> 'draft'
        ) AS valor_vendas_geral,

        COUNT(id) FILTER (
            WHERE status = 'paid'
        ) AS quantidade_vendas_paid,

        SUM(total) FILTER (
            WHERE status = 'paid'
        ) AS valor_vendas_paid

    FROM orders

    WHERE LOWER(channel) = 'pos'

    GROUP BY placed_at::date
),

calendario_com_vendas AS (
    SELECT
        calendario.data,
        calendario.numero_dia_semana,
        calendario.dia_semana,

        COALESCE(vendas.quantidade_vendas_geral, 0)
            AS quantidade_vendas_geral,

        COALESCE(vendas.valor_vendas_geral, 0)
            AS valor_vendas_geral,

        COALESCE(vendas.quantidade_vendas_paid, 0)
            AS quantidade_vendas_paid,

        COALESCE(vendas.valor_vendas_paid, 0)
            AS valor_vendas_paid

    FROM dim_calendario AS calendario

    LEFT JOIN vendas_por_dia AS vendas
        ON vendas.data = calendario.data
)

SELECT
    dia_semana,

    COUNT(*) AS quantidade_dias,

    COUNT(*) FILTER (
        WHERE quantidade_vendas_geral = 0
    ) AS dias_sem_venda_geral,

    COUNT(*) FILTER (
        WHERE quantidade_vendas_paid = 0
    ) AS dias_sem_venda_apenas_paid,

    SUM(valor_vendas_geral)
        AS faturamento_geral,

    SUM(valor_vendas_paid)
        AS faturamento_apenas_paid,

    ROUND(
        AVG(valor_vendas_geral),
        2
    ) AS media_vendas_dia_geral,

    ROUND(
        AVG(valor_vendas_paid),
        2
    ) AS media_vendas_dia_apenas_paid,

    ROUND(
        (
            PERCENTILE_CONT(0.5) WITHIN GROUP (
                ORDER BY valor_vendas_geral
            )
        )::numeric,
        2
    ) AS mediana_vendas_dia_geral,

    ROUND(
        (
            PERCENTILE_CONT(0.5) WITHIN GROUP (
                ORDER BY valor_vendas_paid
            )
        )::numeric,
        2
    ) AS mediana_vendas_dia_apenas_paid

FROM calendario_com_vendas

GROUP BY
    numero_dia_semana,
    dia_semana

ORDER BY numero_dia_semana;