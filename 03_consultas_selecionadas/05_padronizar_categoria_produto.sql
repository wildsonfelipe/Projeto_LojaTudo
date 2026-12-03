
-- PROJETO LOJATUDO
-- FASE 3 - ETAPA 15
-- PADRONIZACAO FINAL DAS CATEGORIAS

UPDATE dw.dim_produto
SET categoria = 'Casa e Cozinha'
WHERE categoria = 'Casa & Cozinha';



-- AUDITORIA DAS CATEGORIAS PADRONIZADAS

SELECT
    categoria,
    COUNT(*) AS quantidade
FROM dw.dim_produto
GROUP BY categoria
ORDER BY categoria;
