-- PROJETO LOJATUDO
-- IMPORTACAO DOS CSVs PARA O STAGING
-- Executar com psql em banco de teste preparado.
-- Os caminhos sao relativos a pasta raiz do pacote.
-- Nao executar no banco original preenchido.

\set ON_ERROR_STOP on

\copy staging.clientes (id_cliente,nome_cliente,email,cidade,estado,telefone,data_cadastro) FROM '05_dados_originais/clientes.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8');

\copy staging.funcionarios (id_funcionario,nome_funcionario,cargo,data_admissao,ativo) FROM '05_dados_originais/funcionarios.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8');

\copy staging.produtos (id_produto,nome_produto,categoria,preco_lista,ativo) FROM '05_dados_originais/produtos.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8');

\copy staging.pedidos (id_pedido,id_cliente,data_pedido,status_pedido,canal_venda,id_funcionario) FROM '05_dados_originais/pedidos.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8');

\copy staging.itens_pedido (id_item,id_pedido,id_produto,quantidade,preco_unitario) FROM '05_dados_originais/itens_pedido.csv' WITH (FORMAT csv, HEADER true, DELIMITER ';', ENCODING 'UTF8');

-- AUDITORIA DE REGISTROS

SELECT 'clientes' AS tabela, COUNT(*) AS total
FROM staging.clientes

UNION ALL
SELECT 'funcionarios', COUNT(*)
FROM staging.funcionarios

UNION ALL
SELECT 'produtos', COUNT(*)
FROM staging.produtos

UNION ALL
SELECT 'pedidos', COUNT(*)
FROM staging.pedidos

UNION ALL
SELECT 'itens_pedido', COUNT(*)
FROM staging.itens_pedido;