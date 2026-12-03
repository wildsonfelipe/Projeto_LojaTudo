
-- PROJETO LOJATUDO
-- FASE 3 - ETAPA 16
-- TRANSFORMACAO E CARGA DA DIM_TEMPO

WITH datas_tratadas AS (
    SELECT
        CASE
            WHEN TRIM(data_pedido) ~ '^[0-9]{4}[-/][0-9]{2}[-/][0-9]{2}$'
                THEN REPLACE(TRIM(data_pedido), '/', '-')::DATE
            WHEN TRIM(data_pedido) ~ '^[0-9]{2}[-/][0-9]{2}[-/][0-9]{4}$'
                THEN (
                    SUBSTRING(TRIM(data_pedido), 7, 4) || '-' ||
                    SUBSTRING(TRIM(data_pedido), 4, 2) || '-' ||
                    SUBSTRING(TRIM(data_pedido), 1, 2)
                )::DATE
            ELSE NULL
        END AS data_pedido
    FROM staging.pedidos
),
limites AS (
    SELECT
        MIN(data_pedido) AS data_inicio,
        MAX(data_pedido) AS data_fim
    FROM datas_tratadas
),
calendario AS (
    SELECT
        gs.dia::DATE AS data_completa
    FROM limites l
    CROSS JOIN LATERAL generate_series(
        l.data_inicio::TIMESTAMP,
        l.data_fim::TIMESTAMP,
        INTERVAL '1 day'
    ) AS gs(dia)
)
INSERT INTO dw.dim_tempo (
    sk_tempo,
    data_completa,
    dia,
    mes,
    nome_mes,
    trimestre,
    ano,
    dia_semana
)
SELECT
    TO_CHAR(data_completa, 'YYYYMMDD')::INTEGER,
    data_completa,
    EXTRACT(DAY FROM data_completa)::INTEGER,
    EXTRACT(MONTH FROM data_completa)::INTEGER,
    CASE EXTRACT(MONTH FROM data_completa)::INTEGER
        WHEN 1 THEN 'Janeiro'
        WHEN 2 THEN 'Fevereiro'
        WHEN 3 THEN 'Março'
        WHEN 4 THEN 'Abril'
        WHEN 5 THEN 'Maio'
        WHEN 6 THEN 'Junho'
        WHEN 7 THEN 'Julho'
        WHEN 8 THEN 'Agosto'
        WHEN 9 THEN 'Setembro'
        WHEN 10 THEN 'Outubro'
        WHEN 11 THEN 'Novembro'
        WHEN 12 THEN 'Dezembro'
    END,
    EXTRACT(QUARTER FROM data_completa)::INTEGER,
    EXTRACT(YEAR FROM data_completa)::INTEGER,
    EXTRACT(ISODOW FROM data_completa)::INTEGER
FROM calendario
ON CONFLICT (data_completa) DO NOTHING;



-- PROJETO LOJATUDO
-- AUDITORIA DA DIM_TEMPO

SELECT
    COUNT(*) AS total_dias,
    COUNT(DISTINCT data_completa) AS datas_distintas,
    MIN(data_completa) AS primeira_data,
    MAX(data_completa) AS ultima_data,
    MAX(data_completa) - MIN(data_completa) + 1
        AS dias_no_intervalo
FROM dw.dim_tempo;



SELECT *
FROM dw.dim_tempo
ORDER BY data_completa
LIMIT 10;
