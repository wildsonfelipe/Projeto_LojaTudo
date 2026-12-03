
-- ============================================
-- PROJETO LOJATUDO
-- FASE 4 - ETAPA 23
-- ANALISE OLAP: CANAIS DE VENDAS
-- ============================================

SELECT
    canal_venda,

    COUNT(DISTINCT id_pedido_origem)
        AS total_pedidos,

    COUNT(*) AS total_itens,

    SUM(quantidade) AS unidades_vendidas,

    SUM(valor_total) AS faturamento,

    ROUND(
        SUM(valor_total) /
        NULLIF(
            COUNT(DISTINCT id_pedido_origem), 0
        ), 2
    ) AS ticket_medio,

    ROUND(
        SUM(valor_total) * 100.0 /
        NULLIF(SUM(SUM(valor_total)) OVER (), 0),
        2
    ) AS participacao_percentual

FROM dw.fato_vendas

WHERE status_pedido = 'CONCLUÍDO'

GROUP BY canal_venda

ORDER BY faturamento DESC;
