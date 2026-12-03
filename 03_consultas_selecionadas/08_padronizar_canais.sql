
-- ============================================
-- PROJETO LOJATUDO
-- FASE 4 - ETAPA 23
-- PADRONIZACAO DOS CANAIS DE VENDA
-- ============================================

UPDATE dw.fato_vendas
SET canal_venda =
    CASE UPPER(TRIM(canal_venda))
        WHEN 'SITE' THEN 'Site'
        WHEN 'APLICATIVO' THEN 'Aplicativo'
        WHEN 'WHATSAPP' THEN 'WhatsApp'
        WHEN 'LOJA FÍSICA' THEN 'Loja Física'
        WHEN 'LOJA FISICA' THEN 'Loja Física'
        ELSE TRIM(canal_venda)
    END
WHERE UPPER(TRIM(canal_venda)) IN (
    'SITE',
    'APLICATIVO',
    'WHATSAPP',
    'LOJA FÍSICA',
    'LOJA FISICA'
);


-- ============================================
-- PROJETO LOJATUDO
-- AUDITORIA FINAL DOS CANAIS DE VENDA
-- ============================================

SELECT
    canal_venda,
    COUNT(DISTINCT id_pedido_origem)
        AS total_pedidos,
    SUM(quantidade)
        AS unidades_vendidas,
    SUM(valor_total)
        AS faturamento,
    ROUND(
        SUM(valor_total) * 100.0 /
        NULLIF(SUM(SUM(valor_total)) OVER (), 0),
        2
    ) AS participacao_percentual
FROM dw.fato_vendas
WHERE status_pedido = 'CONCLUÍDO'
GROUP BY canal_venda
ORDER BY faturamento DESC;

