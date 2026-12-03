
-- PROJETO LOJATUDO
-- FASE 3 - ETAPA 17
-- TRANSFORMACAO E CARGA DA FATO_VENDAS

WITH pedidos_tratados AS (
    SELECT
        TRIM(id_pedido)::INTEGER AS id_pedido,
        TRIM(id_cliente)::INTEGER AS id_cliente,
        NULLIF(TRIM(id_funcionario), '')::INTEGER
            AS id_funcionario,
        TRIM(canal_venda) AS canal_venda,

        CASE
            WHEN UPPER(TRIM(status_pedido))
                IN ('CONCLUIDO', 'CONCLUÍDO')
                THEN 'CONCLUÍDO'
            WHEN UPPER(TRIM(status_pedido)) = 'CANCELADO'
                THEN 'CANCELADO'
            WHEN UPPER(TRIM(status_pedido)) = 'PENDENTE'
                THEN 'PENDENTE'
        END AS status_pedido,

        CASE
            WHEN TRIM(data_pedido) ~
                '^[0-9]{4}[-/][0-9]{2}[-/][0-9]{2}$'
            THEN REPLACE(TRIM(data_pedido), '/', '-')::DATE

            WHEN TRIM(data_pedido) ~
                '^[0-9]{2}[-/][0-9]{2}[-/][0-9]{4}$'
            THEN (
                SUBSTRING(TRIM(data_pedido), 7, 4) || '-' ||
                SUBSTRING(TRIM(data_pedido), 4, 2) || '-' ||
                SUBSTRING(TRIM(data_pedido), 1, 2)
            )::DATE
        END AS data_pedido
    FROM staging.pedidos
),
funcionario_tecnico AS (
    SELECT sk_funcionario
    FROM dw.dim_funcionario
    WHERE id_funcionario_origem IS NULL
      AND nome_funcionario = 'Sem funcionário associado'
)
INSERT INTO dw.fato_vendas (
    id_item_origem,
    id_pedido_origem,
    sk_cliente,
    sk_produto,
    sk_tempo,
    sk_funcionario,
    quantidade,
    preco_unitario,
    valor_total,
    status_pedido,
    canal_venda
)
SELECT
    TRIM(i.id_item)::INTEGER,
    p.id_pedido,
    c.sk_cliente,
    pr.sk_produto,
    t.sk_tempo,
    COALESCE(f.sk_funcionario, ft.sk_funcionario),
    TRIM(i.quantidade)::INTEGER,
    REPLACE(TRIM(i.preco_unitario), ',', '.')::NUMERIC(10,2),
    (
        TRIM(i.quantidade)::NUMERIC *
        REPLACE(TRIM(i.preco_unitario), ',', '.')::NUMERIC
    )::NUMERIC(12,2),
    p.status_pedido,
    p.canal_venda
FROM staging.itens_pedido i
JOIN pedidos_tratados p
    ON TRIM(i.id_pedido)::INTEGER = p.id_pedido
JOIN dw.dim_cliente c
    ON c.id_cliente_origem = p.id_cliente
JOIN dw.dim_produto pr
    ON pr.id_produto_origem = TRIM(i.id_produto)::INTEGER
JOIN dw.dim_tempo t
    ON t.data_completa = p.data_pedido
LEFT JOIN dw.dim_funcionario f
    ON f.id_funcionario_origem = p.id_funcionario
CROSS JOIN funcionario_tecnico ft
ON CONFLICT (id_item_origem)
DO UPDATE SET
    id_pedido_origem = EXCLUDED.id_pedido_origem,
    sk_cliente = EXCLUDED.sk_cliente,
    sk_produto = EXCLUDED.sk_produto,
    sk_tempo = EXCLUDED.sk_tempo,
    sk_funcionario = EXCLUDED.sk_funcionario,
    quantidade = EXCLUDED.quantidade,
    preco_unitario = EXCLUDED.preco_unitario,
    valor_total = EXCLUDED.valor_total,
    status_pedido = EXCLUDED.status_pedido,
    canal_venda = EXCLUDED.canal_venda;
