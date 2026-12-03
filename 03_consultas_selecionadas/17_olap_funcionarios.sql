
-- ============================================
-- PROJETO LOJATUDO
-- FASE 4 - ETAPA 24
-- OLAP: DESEMPENHO DOS FUNCIONARIOS
-- ============================================

SELECT
    CASE
        WHEN d.id_funcionario_origem IS NULL
            THEN 'SEM ATRIBUICAO'
        ELSE 'FUNCIONARIO IDENTIFICADO'
    END AS tipo_registro,

    d.nome_funcionario,
    d.cargo,

    COUNT(DISTINCT f.id_pedido_origem)
        AS pedidos_concluidos,

    COUNT(*) AS total_itens,

    SUM(f.quantidade)
        AS unidades_vendidas,

    SUM(f.valor_total)
        AS faturamento,

    ROUND(
        SUM(f.valor_total) /
        NULLIF(
            COUNT(DISTINCT f.id_pedido_origem), 0
        ), 2
    ) AS ticket_medio

FROM dw.fato_vendas f

INNER JOIN dw.dim_funcionario d
    ON f.sk_funcionario = d.sk_funcionario

WHERE f.status_pedido = 'CONCLUÍDO'

GROUP BY
    d.sk_funcionario,
    d.id_funcionario_origem,
    d.nome_funcionario,
    d.cargo

ORDER BY
    CASE
        WHEN d.id_funcionario_origem IS NULL
            THEN 1
        ELSE 0
    END,
    faturamento DESC;
