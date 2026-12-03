
-- PROJETO LOJATUDO
-- FASE 3 - ETAPA 15
-- CARGA DA DIMENSAO PRODUTO
WITH preparacao AS (
    SELECT
        TRIM(id_produto)::INTEGER AS id_produto_origem,
        TRIM(nome_produto) AS nome_produto,
        TRIM(categoria) AS categoria_original,
        TRANSLATE(
            LOWER(REGEXP_REPLACE(TRIM(categoria), '[[:space:]]+', ' ', 'g')),
            'áàâãäéèêëíìîïóòôõöúùûüç',
            'aaaaaeeeeiiiiooooouuuuc'
        ) AS categoria_chave,
        REPLACE(TRIM(preco_lista), ',', '.')::NUMERIC(10,2) AS preco_lista,
        CASE
            WHEN UPPER(TRIM(ativo)) = 'SIM' THEN TRUE
            WHEN UPPER(TRIM(ativo)) IN ('NAO', 'NÃO') THEN FALSE
            ELSE NULL
        END AS ativo
    FROM staging.produtos
),
tratamento AS (
    SELECT
        id_produto_origem,
        nome_produto,
        CASE categoria_chave
            WHEN 'acessorios' THEN 'Acessórios'
            WHEN 'casa e cozinha' THEN 'Casa e Cozinha'
            WHEN 'eletronicos' THEN 'Eletrônicos'
            WHEN 'informatica' THEN 'Informática'
            ELSE INITCAP(LOWER(REGEXP_REPLACE(categoria_original, '[[:space:]]+', ' ', 'g')))
        END AS categoria,
        preco_lista,
        ativo
    FROM preparacao
)
INSERT INTO dw.dim_produto (
    id_produto_origem,
    nome_produto,
    categoria,
    preco_lista,
    ativo
)
SELECT
    id_produto_origem,
    nome_produto,
    categoria,
    preco_lista,
    ativo
FROM tratamento
ON CONFLICT (id_produto_origem)
DO UPDATE SET
    nome_produto = EXCLUDED.nome_produto,
    categoria = EXCLUDED.categoria,
    preco_lista = EXCLUDED.preco_lista,
    ativo = EXCLUDED.ativo;
