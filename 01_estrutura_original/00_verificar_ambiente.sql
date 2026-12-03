-- LOJATUDO | FASE 2 | 00 - CONFERIR AMBIENTE
-- Executar primeiro no DBeaver, conectado ao banco postgres.
-- Consulta apenas dados; nao faz modificacoes.
SELECT current_database() AS banco_atual,
       current_user AS usuario,
       current_schema() AS esquema,
       version() AS versao;

SELECT datname AS banco_existente
FROM pg_database
WHERE datname = 'lojatudo_dw_v2';
