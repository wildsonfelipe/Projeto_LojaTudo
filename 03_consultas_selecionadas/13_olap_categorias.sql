
-- ============================================
-- PROJETO LOJATUDO
-- FASE 4 - ETAPA 20
-- ANALISE OLAP: VENDAS POR CATEGORIA
-- ============================================

SELECT
    p.categoria,
    COUNT(DISTINCT f.id_pedido_origem)
        AS pedidos,
    COUNT(*) AS total_itens,
    SUM(f.quantidade)
        AS unidades_vendidas,
    SUM(f.valor_total)
        AS faturamento,
    ROUND(
        SUM(f.valor_total) * 100.0 /
        NULLIF(
            SUM(SUM(f.valor_total)) OVER (), 0
        ), 2
    ) AS percentual_faturamento

FROM dw.fato_vendas f
INNER JOIN dw.dim_produto p
    ON f.sk_produto = p.sk_produto

WHERE f.status_pedido = 'CONCLUÍDO'

GROUP BY p.categoria

ORDER BY faturamento DESC;
