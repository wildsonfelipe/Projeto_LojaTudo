
-- PROJETO LOJATUDO
-- VERIFICACAO FINAL DE REGISTROS INVALIDOS

SELECT
    COUNT(*) FILTER (
        WHERE quantidade IS NULL
           OR quantidade <= 0
           OR preco_unitario IS NULL
           OR preco_unitario < 0
           OR valor_total IS NULL
           OR valor_total < 0
    ) AS registros_invalidos
FROM dw.fato_vendas;
