
-- PROJETO LOJATUDO
-- AUDITORIA FINAL DA FATO_VENDAS

SELECT
    COUNT(*) AS total_itens,
    COUNT(DISTINCT id_item_origem) AS ids_distintos,
    COUNT(DISTINCT id_pedido_origem) AS pedidos_representados,
    COUNT(*) FILTER (
        WHERE sk_funcionario = 1
    ) AS itens_funcionario_tecnico,
    SUM(valor_total) AS valor_total_bruto,
    COUNT(*) FILTER (
        WHERE valor_total <> quantidade * preco_unitario
    ) AS valores_incorretos
FROM dw.fato_vendas;
