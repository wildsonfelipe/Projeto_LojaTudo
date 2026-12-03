-- LOJATUDO | FASE 2 | 03 - PREPARAR TABELAS DE ENTRADA DOS CSVs
-- Schema staging = area de entrada dos dados BRUTOS.
-- Guardamos campos como TEXT pois arquivos contem formatos diferentes,
-- especialmente datas, ativo, nomes e cidades.
-- Nao executar se o banco nao for lojatudo_dw_v2.
DO $$ BEGIN
    IF current_database() <> 'lojatudo_dw_v2' THEN
        RAISE EXCEPTION 'Conecte-se a lojatudo_dw_v2 antes de executar';
    END IF;
END $$;

CREATE TABLE staging.clientes (
    id_cliente TEXT, nome_cliente TEXT, email TEXT, cidade TEXT,
    estado TEXT, telefone TEXT, data_cadastro TEXT
);
CREATE TABLE staging.funcionarios (
    id_funcionario TEXT, nome_funcionario TEXT, cargo TEXT,
    data_admissao TEXT, ativo TEXT
);
CREATE TABLE staging.produtos (
    id_produto TEXT, nome_produto TEXT, categoria TEXT,
    preco_lista TEXT, ativo TEXT
);
CREATE TABLE staging.pedidos (
    id_pedido TEXT, id_cliente TEXT, data_pedido TEXT,
    status_pedido TEXT, canal_venda TEXT, id_funcionario TEXT
);
CREATE TABLE staging.itens_pedido (
    id_item TEXT, id_pedido TEXT, id_produto TEXT,
    quantidade TEXT, preco_unitario TEXT
);
