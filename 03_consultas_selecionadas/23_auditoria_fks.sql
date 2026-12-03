
-- ============================================
-- PROJETO LOJATUDO
-- FASE 5 - ETAPA 26
-- AUDITORIA ESTRUTURAL DO MODELO ESTRELA
-- ============================================

SELECT
    c.conname AS nome_restricao,

    pg_get_constraintdef(c.oid)
        AS relacionamento,

    CASE
        WHEN c.convalidated = TRUE
            THEN 'VALIDADA'
        ELSE 'NAO VALIDADA'
    END AS situacao

FROM pg_constraint c

INNER JOIN pg_class t
    ON t.oid = c.conrelid

INNER JOIN pg_namespace n
    ON n.oid = t.relnamespace

WHERE n.nspname = 'dw'
  AND t.relname = 'fato_vendas'
  AND c.contype = 'f'

ORDER BY c.conname;
