# Projeto LojaTudo — OLTP, ETL, Data Warehouse e OLAP

Projeto academico desenvolvido para modelagem,
implementacao e analise de dados de vendas.

## Tecnologias
- PostgreSQL 19
- DBeaver
- SQL
- PowerShell
- Modelagem dimensional (modelo estrela)

## Estrutura
- 01_estrutura_original: scripts estruturais SQL
- 03_consultas_selecionadas: auditorias e analises OLAP
- 04_documentacao: documentacao tecnica
- 05_dados_originais: cinco arquivos CSV
- 06_etl_reproducao: script de importacao
- Modelagem LojaTudo: diagramas do projeto

## Resultados do banco validado
- 96 clientes
- 15 funcionarios reais
- 40 produtos
- 610 pedidos
- 1.399 itens de pedidos
- 636 registros na dimensao tempo

Faturamento dos pedidos concluidos:
R$ 885.537,71

## Status
O banco original e seu backup foram validados.
A importacao dos CSVs foi reproduzida em banco isolado.
A reproducao completa das transformacoes do DW
ainda esta em verificacao.

## Observacoes
Os scripts estruturais originais podem conter
verificacoes do nome do banco.
O script de importacao utiliza psql e caminhos relativos.
Nao executar diretamente no banco de producao.

## Autor
Wildson Felipe
Projeto academico — Ciencia de Dados — 2026
