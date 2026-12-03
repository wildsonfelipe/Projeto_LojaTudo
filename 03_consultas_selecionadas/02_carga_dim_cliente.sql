
-- ==============================================
-- PROJETO LOJATUDO
-- FASE 3 - ETAPA 13
-- TRANSFORMACAO E CARGA DA DIM_CLIENTE
-- ==============================================

WITH origem AS (
    SELECT
        TRIM(id_cliente)::INTEGER AS id_cliente_origem,
        TRIM(nome_cliente) AS nome_cliente,
        NULLIF(TRIM(email), '') AS email,
        NULLIF(TRIM(cidade), '') AS cidade,
        NULLIF(TRIM(estado), '') AS estado,
        NULLIF(TRIM(telefone), '') AS telefone,
        NULLIF(TRIM(data_cadastro), '') AS data_original
    FROM staging.clientes
),

tratamento AS (
    SELECT
        *,
        CASE
            -- Datas AAAA-MM-DD ou AAAA/MM/DD
            WHEN data_original ~
                '^[0-9]{4}[-/][0-9]{2}[-/][0-9]{2}$'
            THEN REPLACE(data_original, '/', '-')

            -- Datas DD-MM-AAAA ou DD/MM/AAAA
            WHEN data_original ~
                '^[0-9]{2}[-/][0-9]{2}[-/][0-9]{4}$'
            THEN
                SUBSTRING(data_original, 7, 4) || '-' ||
                SUBSTRING(data_original, 4, 2) || '-' ||
                SUBSTRING(data_original, 1, 2)

            ELSE NULL
        END AS data_iso
    FROM origem
)

INSERT INTO dw.dim_cliente (
    id_cliente_origem,
    nome_cliente,
    email,
    cidade,
    estado,
    telefone,
    data_cadastro
)

SELECT
    id_cliente_origem,
    nome_cliente,
    email,
    cidade,
    estado,
    telefone,
    data_iso::DATE
FROM tratamento

ON CONFLICT (id_cliente_origem)
DO UPDATE SET
    nome_cliente = EXCLUDED.nome_cliente,
    email = EXCLUDED.email,
    cidade = EXCLUDED.cidade,
    estado = EXCLUDED.estado,
    telefone = EXCLUDED.telefone,
    data_cadastro = EXCLUDED.data_cadastro;
