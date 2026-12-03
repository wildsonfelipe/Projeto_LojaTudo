
-- ============================================
-- PROJETO LOJATUDO
-- FASE 4 - ETAPA 18
-- ANALISE OLAP: SITUACAO DAS VENDAS
-- ============================================

SELECT
    status_pedido,

    COUNT(DISTINCT id_pedido_origem)
        AS total_pedidos,

    COUNT(*)
        AS total_itens,

    SUM(quantidade)
        AS unidades_registradas,

    SUM(valor_total)
        AS valor_total

FROM dw.fato_vendas

GROUP BY status_pedido

ORDER BY
    CASE status_pedido
        WHEN 'CONCLUÍDO' THEN 1
        WHEN 'PENDENTE' THEN 2
        WHEN 'CANCELADO' THEN 3
        ELSE 4
    END;
