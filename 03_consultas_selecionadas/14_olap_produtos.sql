
-- ============================================
-- PROJETO LOJATUDO
-- FASE 4 - ETAPA 21
-- OLAP: TOP 10 PRODUTOS POR FATURAMENTO
-- ============================================

SELECT
    p.id_produto_origem,
    p.nome_produto,
    p.categoria,

    COUNT(DISTINCT f.id_pedido_origem)
        AS total_pedidos,

    SUM(f.quantidade)
        AS unidades_vendidas,

    SUM(f.valor_total)
        AS faturamento_total

FROM dw.fato_vendas f

INNER JOIN dw.dim_produto p
    ON f.sk_produto = p.sk_produto

WHERE f.status_pedido = 'CONCLUÍDO'

GROUP BY
    p.id_produto_origem,
    p.nome_produto,
    p.categoria

ORDER BY
    faturamento_total DESC,
    p.id_produto_origem

LIMIT 10;
