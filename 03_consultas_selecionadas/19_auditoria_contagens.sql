
-- ============================================
-- PROJETO LOJATUDO
-- FASE 5 - ETAPA 25
-- AUDITORIA GERAL DO DATA WAREHOUSE
-- VERIFICACAO DAS TABELAS
-- ============================================

SELECT
    'DIM_CLIENTE' AS tabela,
    COUNT(*) AS total_registros
FROM dw.dim_cliente

UNION ALL

SELECT
    'DIM_FUNCIONARIO',
    COUNT(*)
FROM dw.dim_funcionario

UNION ALL

SELECT
    'DIM_PRODUTO',
    COUNT(*)
FROM dw.dim_produto

UNION ALL

SELECT
    'DIM_TEMPO',
    COUNT(*)
FROM dw.dim_tempo

UNION ALL

SELECT
    'FATO_VENDAS',
    COUNT(*)
FROM dw.fato_vendas

ORDER BY tabela;
