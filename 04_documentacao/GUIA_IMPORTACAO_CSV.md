# Guia de importação dos CSVs — STAGING (a validar em um banco de teste)

A análise dos scripts mostrou que a carga inicial dos CSVs para `staging` **não está documentada** nos scripts recebidos. Os campos nas cinco tabelas foram criados como `TEXT` para preservar o conteúdo bruto.

## Arquivos necessários

- `clientes.csv`: `id_cliente;nome_cliente;email;cidade;estado;telefone;data_cadastro`
- `funcionarios.csv`: `id_funcionario;nome_funcionario;cargo;data_admissao;ativo`
- `produtos.csv`: `id_produto;nome_produto;categoria;preco_lista;ativo`
- `pedidos.csv`: `id_pedido;id_cliente;data_pedido;status_pedido;canal_venda;id_funcionario`
- `itens_pedido.csv`: `id_item;id_pedido;id_produto;quantidade;preco_unitario`

## Configurações no DBeaver

1. Abra um **banco novo e vazio de testes**; não repita a importação em `lojatudo_dw_v2` nem no banco restaurado, pois as tabelas originais já possuem dados.
2. No navegador de banco, selecione o schema `staging`, abra uma tabela (ex.: `clientes`) e utilize a opção de importação de dados CSV.
3. Escolha o arquivo correspondente e configure: delimitador `;`, cabeçalho presente, codificação UTF-8. Verifique o mapeamento exato das colunas e a prévia antes de importar.
4. Repita para as cinco tabelas.
5. Confirme os resultados por `SELECT COUNT(*) FROM staging.<tabela>;` e compare com o conjunto de origem: clientes 96; funcionários 15; produtos 40; pedidos 610; itens_pedido 1.399.
6. Só depois execute as transformações ETL.

**Observação:** exemplos de CSVs fornecidos anteriormente na conversa usam `;` e incluem BOM UTF-8 na primeira linha; estes fatos foram verificados nos arquivos de referência disponíveis para esta revisão, mas a localização e o nome exato dos arquivos no computador devem ser conferidos.

## Pendência para reprodutibilidade

Gerar um procedimento automatizado de `\copy` **após definir um banco descartável de testes e confirmar os caminhos dos cinco CSVs**. Não inclua importações destrutivas ou credenciais explícitas no repositório público.
