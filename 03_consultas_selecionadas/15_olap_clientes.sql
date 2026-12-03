
-- ============================================
-- PROJETO LOJATUDO
-- FASE 4 - ETAPA 22
-- OLAP: TOP 10 CLIENTES POR FATURAMENTO
-- ============================================

SELECT
    c.id_cliente_origem,
    c.nome_cliente,
    c.cidade,
    c.estado,

    COUNT(DISTINCT f.id_pedido_origem)
        AS total_pedidos,

    SUM(f.quantidade)
        AS unidades_compradas,

    SUM(f.valor_total)
        AS valor_total_compras,

    ROUND(
        SUM(f.valor_total) /
        NULLIF(
            COUNT(DISTINCT f.id_pedido_origem), 0
        ), 2
    ) AS ticket_medio

FROM dw.fato_vendas f

INNER JOIN dw.dim_cliente c
    ON f.sk_cliente = c.sk_cliente

WHERE f.status_pedido = 'CONCLUÍDO'

GROUP BY
    c.id_cliente_origem,
    c.nome_cliente,
    c.cidade,
    c.estado

ORDER BY
    valor_total_compras DESC,
    c.id_cliente_origem

LIMIT 10;
