
-- ============================================
-- PROJETO LOJATUDO
-- FASE 5 - ETAPA 25
-- AUDITORIA FINANCEIRA FINAL
-- ============================================

SELECT
    COUNT(*) AS total_itens,

    COUNT(DISTINCT id_item_origem)
        AS ids_distintos,

    COUNT(DISTINCT id_pedido_origem)
        AS total_pedidos,

    SUM(valor_total)
        AS valor_bruto,

    COALESCE(
        SUM(valor_total) FILTER (
            WHERE status_pedido = 'CONCLUÍDO'
        ), 0
    ) AS faturamento_concluido,

    COALESCE(
        SUM(valor_total) FILTER (
            WHERE status_pedido = 'PENDENTE'
        ), 0
    ) AS valor_pendente,

    COALESCE(
        SUM(valor_total) FILTER (
            WHERE status_pedido = 'CANCELADO'
        ), 0
    ) AS valor_cancelado,

    COUNT(*) FILTER (
        WHERE valor_total IS DISTINCT FROM
              quantidade * preco_unitario
    ) AS calculos_incorretos,

    COUNT(*) FILTER (
        WHERE quantidade IS NULL
           OR quantidade <= 0
           OR preco_unitario IS NULL
           OR preco_unitario < 0
           OR valor_total IS NULL
           OR valor_total < 0
    ) AS registros_invalidos

FROM dw.fato_vendas;
