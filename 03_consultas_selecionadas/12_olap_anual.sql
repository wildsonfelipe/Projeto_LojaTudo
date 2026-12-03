
-- ============================================
-- PROJETO LOJATUDO
-- FASE 4 - ETAPA 19
-- ANALISE OLAP: FATURAMENTO ANUAL
-- ============================================

SELECT
    COALESCE(
        t.ano::TEXT,
        'TOTAL GERAL'
    ) AS ano,
    COUNT(DISTINCT f.id_pedido_origem)
        AS pedidos_concluidos,
    COUNT(*) AS total_itens,
    SUM(f.quantidade) AS unidades_vendidas,
    SUM(f.valor_total) AS faturamento
FROM dw.fato_vendas f
INNER JOIN dw.dim_tempo t
    ON f.sk_tempo = t.sk_tempo
WHERE f.status_pedido = 'CONCLUÍDO'
GROUP BY ROLLUP(t.ano)
ORDER BY t.ano NULLS LAST;
