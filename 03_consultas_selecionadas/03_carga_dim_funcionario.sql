
-- PROJETO LOJATUDO
-- FASE 3 - ETAPA 14
-- CARGA DA DIMENSAO FUNCIONARIO
WITH origem AS (
    SELECT
        TRIM(id_funcionario)::INTEGER AS id_funcionario_origem,
        TRIM(nome_funcionario) AS nome_funcionario,
        TRIM(cargo) AS cargo,
        NULLIF(TRIM(data_admissao), '') AS data_original,
        UPPER(TRIM(ativo)) AS ativo_original
    FROM staging.funcionarios
),
tratamento AS (
    SELECT
        id_funcionario_origem,
        nome_funcionario,
        cargo,
        CASE
            WHEN data_original ~ '^[0-9]{4}[-/][0-9]{2}[-/][0-9]{2}$'
                THEN REPLACE(data_original, '/', '-')::DATE
            WHEN data_original ~ '^[0-9]{2}[-/][0-9]{2}[-/][0-9]{4}$'
                THEN (
                    SUBSTRING(data_original, 7, 4) || '-' ||
                    SUBSTRING(data_original, 4, 2) || '-' ||
                    SUBSTRING(data_original, 1, 2)
                )::DATE
            ELSE NULL
        END AS data_admissao,
        CASE
            WHEN ativo_original = 'SIM' THEN TRUE
            WHEN ativo_original IN ('NAO', 'NÃO') THEN FALSE
            ELSE NULL
        END AS ativo
    FROM origem
)
INSERT INTO dw.dim_funcionario (
    id_funcionario_origem,
    nome_funcionario,
    cargo,
    data_admissao,
    ativo
)
SELECT
    id_funcionario_origem,
    nome_funcionario,
    cargo,
    data_admissao,
    ativo
FROM tratamento
ON CONFLICT (id_funcionario_origem)
DO UPDATE SET
    nome_funcionario = EXCLUDED.nome_funcionario,
    cargo = EXCLUDED.cargo,
    data_admissao = EXCLUDED.data_admissao,
    ativo = EXCLUDED.ativo;
