-- LOJATUDO | FASE 2 | 06 - VALIDACAO E EVIDENCIAS
-- Executar apos 02, 03, 04, 05; capturar prints dos resultados.

-- 1: Os dois schemas e suas tabelas.
SELECT table_schema AS esquema, table_name AS tabela
FROM information_schema.tables
WHERE table_schema IN ('staging', 'dw')
  AND table_type = 'BASE TABLE'
ORDER BY table_schema, table_name;

-- 2: As quatro FKs da tabela de fatos.
SELECT c.conname AS restricao,
       pg_get_constraintdef(c.oid) AS definicao
FROM pg_constraint c
JOIN pg_class t ON t.oid = c.conrelid
JOIN pg_namespace n ON n.oid = t.relnamespace
WHERE n.nspname = 'dw' AND t.relname = 'fato_vendas'
  AND c.contype = 'f'
ORDER BY c.conname;

-- 3: Conferencia de usuarios e privilegios no modelo.
SELECT r.rolname AS usuario,
       has_schema_privilege(r.rolname, 'dw', 'USAGE') AS dw_uso,
       has_table_privilege(r.rolname, 'dw.dim_cliente', 'SELECT') AS dw_leitura,
       has_table_privilege(r.rolname, 'dw.dim_cliente', 'INSERT') AS dw_escrita,
       has_schema_privilege(r.rolname, 'staging', 'USAGE') AS staging_uso
FROM pg_roles r
WHERE r.rolname IN ('user_etl','user_analista')
ORDER BY r.rolname;

-- 4: A fase 2 ainda nao exige carga de dados.
SELECT 'dw.dim_cliente' AS tabela, COUNT(*) AS registros FROM dw.dim_cliente
UNION ALL SELECT 'dw.dim_produto', COUNT(*) FROM dw.dim_produto
UNION ALL SELECT 'dw.dim_funcionario', COUNT(*) FROM dw.dim_funcionario
UNION ALL SELECT 'dw.dim_tempo', COUNT(*) FROM dw.dim_tempo
UNION ALL SELECT 'dw.fato_vendas', COUNT(*) FROM dw.fato_vendas;
