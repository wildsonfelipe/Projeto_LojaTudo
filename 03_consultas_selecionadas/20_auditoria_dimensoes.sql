
-- ============================================
-- PROJETO LOJATUDO
-- FASE 5 - ETAPA 25
-- AUDITORIA DAS CHAVES ESTRANGEIRAS
-- ============================================

SELECT
    c.conname AS nome_restricao,
    pg_get_constraintdef(c.oid) AS relacionamento
FROM pg_constraint c

JOIN pg_class t
    ON t.oid = c.conrelid

JOIN pg_namespace n
    ON n.oid = t.relnamespace

WHERE n.nspname = 'dw'
  AND t.relname = 'fato_vendas'
  AND c.contype = 'f'

ORDER BY c.conname;
