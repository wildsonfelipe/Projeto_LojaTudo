
-- ==================================================
-- PROJETO LOJATUDO
-- FASE 3 - ETAPA 10
-- TRATAMENTO DE FUNCIONARIO NAO INFORMADO
-- ==================================================

INSERT INTO dw.dim_funcionario (
    id_funcionario_origem,
    nome_funcionario,
    cargo,
    data_admissao,
    ativo
)
SELECT
    NULL,
    'Sem funcionário associado',
    'Não informado',
    NULL,
    NULL
WHERE NOT EXISTS (
    SELECT 1
    FROM dw.dim_funcionario
    WHERE id_funcionario_origem IS NULL
      AND nome_funcionario = 'Sem funcionário associado'
);



-- AUDITORIA DO FUNCIONARIO TECNICO

SELECT
    sk_funcionario,
    id_funcionario_origem,
    nome_funcionario,
    cargo,
    ativo
FROM dw.dim_funcionario
WHERE nome_funcionario = 'Sem funcionário associado'
  AND id_funcionario_origem IS NULL;
