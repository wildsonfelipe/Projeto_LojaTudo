
-- ============================================
-- PROJETO LOJATUDO
-- FASE 4 - ETAPA 24
-- AUDITORIA FINANCEIRA DOS FUNCIONARIOS
-- ============================================

SELECT
    CASE
        WHEN d.id_funcionario_origem IS NULL
            THEN 'SEM FUNCIONARIO ASSOCIADO'
        ELSE 'FUNCIONARIOS IDENTIFICADOS'
    END AS grupo,

    COUNT(DISTINCT f.id_pedido_origem)
        AS total_pedidos,

    COUNT(*) AS total_itens,

    SUM(f.quantidade)
        AS unidades_vendidas,

    SUM(f.valor_total)
        AS faturamento

FROM dw.fato_vendas f

INNER JOIN dw.dim_funcionario d
    ON f.sk_funcionario = d.sk_funcionario

WHERE f.status_pedido = 'CONCLUÍDO'

GROUP BY 1
ORDER BY 1;
