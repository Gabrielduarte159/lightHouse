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