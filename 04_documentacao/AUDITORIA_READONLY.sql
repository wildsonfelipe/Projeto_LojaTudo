-- LOJATUDO | AUDITORIA SOMENTE LEITURA
-- Executar APENAS no banco apropriado; nao altera registros.

-- 1. Conferencia do banco atual
SELECT current_database() AS banco, current_user AS usuario;

-- 2. Contagens de todas as tabelas STAGING
SELECT 'staging.clientes' AS tabela, COUNT(*) AS registros FROM staging.clientes
UNION ALL SELECT 'staging.funcionarios', COUNT(*) FROM staging.funcionarios
UNION ALL SELECT 'staging.produtos', COUNT(*) FROM staging.produtos
UNION ALL SELECT 'staging.pedidos', COUNT(*) FROM staging.pedidos
UNION ALL SELECT 'staging.itens_pedido', COUNT(*) FROM staging.itens_pedido
ORDER BY tabela;

-- 3. Contagens de todas as tabelas DW
SELECT 'dw.dim_cliente' AS tabela, COUNT(*) AS registros FROM dw.dim_cliente
UNION ALL SELECT 'dw.dim_funcionario', COUNT(*) FROM dw.dim_funcionario
UNION ALL SELECT 'dw.dim_produto', COUNT(*) FROM dw.dim_produto
UNION ALL SELECT 'dw.dim_tempo', COUNT(*) FROM dw.dim_tempo
UNION ALL SELECT 'dw.fato_vendas', COUNT(*) FROM dw.fato_vendas
ORDER BY tabela;

-- 4. Auditoria financeira por situacao dos pedidos
SELECT
    COUNT(*) AS total_itens,
    COUNT(DISTINCT id_pedido_origem) AS pedidos_distintos,
    SUM(valor_total) AS valor_bruto,
    SUM(valor_total) FILTER (WHERE status_pedido = 'CONCLUÍDO') AS faturamento_concluido,
    COUNT(*) FILTER (
        WHERE valor_total IS DISTINCT FROM quantidade * preco_unitario
    ) AS calculos_incorretos,
    COUNT(*) FILTER (
        WHERE quantidade IS NULL OR quantidade <= 0
           OR preco_unitario IS NULL OR preco_unitario < 0
           OR valor_total IS NULL OR valor_total < 0
    ) AS registros_invalidos
FROM dw.fato_vendas;

-- 5. Auditoria estrutural das quatro chaves estrangeiras
SELECT con.conname AS restricao,
       pg_get_constraintdef(con.oid) AS relacionamento,
       con.convalidated AS validada
FROM pg_constraint con
JOIN pg_class tab ON tab.oid = con.conrelid
JOIN pg_namespace ns ON ns.oid = tab.relnamespace
WHERE ns.nspname = 'dw' AND tab.relname = 'fato_vendas' AND con.contype = 'f'
ORDER BY con.conname;
