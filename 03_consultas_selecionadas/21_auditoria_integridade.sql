
-- ============================================
-- PROJETO LOJATUDO
-- FASE 5 - ETAPA 25
-- AUDITORIA DE INTEGRIDADE REFERENCIAL
-- ============================================

SELECT
    COUNT(*) AS total_vendas,

    COUNT(*) FILTER (
        WHERE c.sk_cliente IS NULL
    ) AS clientes_inexistentes,

    COUNT(*) FILTER (
        WHERE p.sk_produto IS NULL
    ) AS produtos_inexistentes,

    COUNT(*) FILTER (
        WHERE t.sk_tempo IS NULL
    ) AS datas_inexistentes,

    COUNT(*) FILTER (
        WHERE fu.sk_funcionario IS NULL
    ) AS funcionarios_inexistentes

FROM dw.fato_vendas f

LEFT JOIN dw.dim_cliente c
    ON f.sk_cliente = c.sk_cliente

LEFT JOIN dw.dim_produto p
    ON f.sk_produto = p.sk_produto

LEFT JOIN dw.dim_tempo t
    ON f.sk_tempo = t.sk_tempo

LEFT JOIN dw.dim_funcionario fu
    ON f.sk_funcionario = fu.sk_funcionario;
