# Projeto LojaTudo | PostgreSQL • ETL • Data Warehouse • OLAP

**Projeto acadêmico de engenharia e análise de dados**, realizado no curso Técnico em Ciência de Dados da Escola do Futuro do Estado de Goiás Luiz Rassi, no componente **Armazenamento, manipulação e transformação de dados**, sob orientação do **Prof. Cláudio Neves**.

**Autor:** Wildson dos Anjos Felipe  
**Período de desenvolvimento:** novembro–dezembro de 2026  
**Tecnologias:** PostgreSQL 19, DBeaver, SQL, PowerShell e brModelo

## 1. Visão geral

O LojaTudo simula o processo de organização dos dados de uma empresa varejista. A partir de cinco arquivos CSV, o projeto estrutura um ambiente de **staging**, transforma e carrega informações em um **Data Warehouse dimensional** e realiza análises de negócio por meio de SQL.

O trabalho abrange **modelagem OLTP e OLAP, implementação e segurança, ETL, auditoria de dados, consultas analíticas e testes de backup/restauração**.

> **Situação documentada:** o banco principal `lojatudo_dw_v2` foi carregado e auditado. A importação dos CSVs em um banco separado foi reproduzida e validada; a reprodução integral de todas as transformações e cargas nesse segundo banco ainda está pendente. O repositório **não deve ser interpretado como um instalador ETL automatizado e validado de ponta a ponta**.

## 2. Arquitetura

```text
5 arquivos CSV (dados de origem)
           |
           v
schema staging (dados brutos, colunas TEXT)
           |
           v
Auditoria e transformações SQL
- TRIM e tratamento de vazios
- Conversão de datas e números
- Normalização de status, categorias e canais
- Tratamento do funcionário não informado
           |
           v
schema dw (modelo estrela)
  dim_cliente ─────┐
  dim_produto ─────┤
  dim_tempo ───────┼── fato_vendas (1 linha por item de pedido)
  dim_funcionario ─┘
           |
           v
Consultas SQL / Indicadores / Auditorias
```

A tabela `dw.fato_vendas` possui granularidade de **item de pedido**. A quantidade de pedidos é calculada por `COUNT(DISTINCT id_pedido_origem)` quando necessário, evitando contar o mesmo pedido repetidamente.

## 3. Resultados auditados no banco principal

### Quantitativos

| Estrutura | Registros |
|---|---:|
| `staging.clientes` | 96 |
| `staging.funcionarios` | 15 |
| `staging.produtos` | 40 |
| `staging.pedidos` | 610 |
| `staging.itens_pedido` | 1.399 |
| `dw.dim_cliente` | 96 |
| `dw.dim_funcionario` | 16 |
| `dw.dim_produto` | 40 |
| `dw.dim_tempo` | 636 |
| `dw.fato_vendas` | 1.399 |

Os 16 registros de `dim_funcionario` correspondem aos **15 funcionários da origem** e a **um registro técnico** para pedidos sem funcionário associado.

### Indicadores financeiros

| Indicador | Resultado |
|---|---:|
| Pedidos distintos | 610 |
| Pedidos concluídos | 557 |
| Pedidos pendentes | 12 |
| Pedidos cancelados | 41 |
| Valor bruto dos itens, todos os status | R$ 975.642,10 |
| Faturamento de pedidos concluídos | **R$ 885.537,71** |
| Valor de pedidos pendentes | R$ 25.863,59 |
| Valor de pedidos cancelados | R$ 64.240,80 |
| Cálculos financeiros incorretos na auditoria | 0 |
| Registros inválidos na auditoria financeira | 0 |

*Fonte dos resultados: consultas e capturas de auditoria produzidas durante o desenvolvimento. São resultados históricos do banco principal, e não uma medição em tempo real de uma instância pública.*

## 4. Organização do repositório

```text
Projeto_LojaTudo/
├── 01_estrutura_original/       # DDL: schemas, tabelas, modelo estrela e permissões
├── 03_consultas_selecionadas/   # Cargas, ajustes, análises OLAP e auditorias
├── 04_documentacao/            # Relatórios, guias e evidências documentais
├── 05_dados_originais/         # Cinco CSVs utilizados no projeto
├── 06_etl_reproducao/          # Script para importação dos CSVs no teste
├── Modelagem LojaTudo/         # Diagramas conceitual, lógico e estrela
└── README.md
```

O repositório foi organizado para privilegiar os **arquivos relevantes à entrega**. Os históricos recuperados do DBeaver fazem parte do material de desenvolvimento, mas não devem ser confundidos com um roteiro pronto para execução automática.

### Por onde começar

| Para consultar… | Arquivo/pasta |
|---|---|
| Modelos do banco | [`Modelagem LojaTudo/`](Modelagem%20LojaTudo/) |
| Scripts de criação | [`01_estrutura_original/`](01_estrutura_original/) |
| Scripts de carga, análises e auditorias | [`03_consultas_selecionadas/`](03_consultas_selecionadas/) |
| Processo de ETL e ordem de execução | [`04_documentacao/GUIA_ETL_LojaTudo.md`](04_documentacao/GUIA_ETL_LojaTudo.md) |
| Dados utilizados | [`05_dados_originais/`](05_dados_originais/) |
| Arquivo de importação do banco de teste | [`06_etl_reproducao/`](06_etl_reproducao/) |
| Relatório de revisão dos scripts | [`04_documentacao/RELATORIO_ETAPA37.md`](04_documentacao/RELATORIO_ETAPA37.md) |

Os documentos finais da **Fase 4** e o **relatório detalhado do desenvolvimento** podem ser consultados na pasta `04_documentacao` quando publicados. O SQL corrigido da Fase 4 deve ficar em `03_consultas_selecionadas`.

## 5. Entregas por fase

| Fase | Atividades documentadas | Evidências |
|---|---|---|
| **1 — Modelagem** | DER OLTP e modelo estrela OLAP | Diagramas em PDF |
| **2 — Implementação e segurança** | Schemas `staging`/`dw`, DDL, chaves e permissões | Scripts SQL estruturais |
| **3 — ETL** | Importação, auditoria, tratamento e carga das dimensões/fato | Scripts SQL, capturas e [guia de ETL](04_documentacao/GUIA_ETL_LojaTudo.md) |
| **4 — Análise de negócio** | Faturamento mensal, top produtos, média por cidade, crescimento trimestral e clientes sem pedidos | Consultas SQL e relatório com capturas |
| **Auditorias adicionais** | Integridade, valores, contagens, backup e restauração | SQL, logs e documentação de desenvolvimento |

## 6. Qualidade dos dados e decisões técnicas

- **Preservação da origem:** as tabelas `staging` recebem os campos como `TEXT`, permitindo verificar formatos heterogêneos antes das conversões.
- **Datas e valores:** os scripts de carga tratam múltiplos formatos de data e valores monetários, utilizando `DATE` e `NUMERIC` no DW.
- **Funcionário ausente:** foram identificados **341 pedidos sem ID de funcionário**. O modelo utiliza um registro técnico **“Sem funcionário associado”**, preservando a participação desses pedidos na tabela fato.
- **Status de pedidos:** variações são reunidas nos valores `CONCLUÍDO`, `PENDENTE` e `CANCELADO`.
- **Categorias e canais:** scripts específicos padronizam grafias de categorias de produto e de canais de venda. Sua **ordem de execução importa**.
- **Cidades:** a Questão 3 da Fase 4 padroniza as cidades **na consulta**; essa regra **ainda não está incorporada** ao script original de carga de `dim_cliente`.

## 7. Execução e reprodução

**Pré-requisitos:** PostgreSQL, DBeaver (ou `psql`), acesso a um banco descartável de testes e aos cinco arquivos CSV.

1. **Não execute os scripts estruturais diretamente em uma base já carregada.** Alguns utilizam `CREATE TABLE` sem `IF NOT EXISTS` e verificam explicitamente o nome `lojatudo_dw_v2`.
2. Em um **novo banco de testes**, adapte com cuidado as referências de conexão, crie os schemas e as tabelas.
3. Importe os CSVs, separador `;`, cabeçalho presente e codificação UTF-8; confira as cinco contagens de `staging`.
4. Execute as transformações/cargas **na ordem de dependência**, incluindo o funcionário técnico, as quatro dimensões e a tabela fato.
5. Reaplique as padronizações necessárias e execute as auditorias antes das consultas OLAP.

**Roteiro técnico com nomes reais dos arquivos, consultas de verificação e riscos de reexecução:** [Guia de ETL do LojaTudo](04_documentacao/GUIA_ETL_LojaTudo.md).

> **Não execute todos os arquivos de `03_consultas_selecionadas` em lote.** Essa pasta contém consultas de leitura, comandos `INSERT`/`UPDATE` e análises históricas anteriores às padronizações.

## 8. Segurança e limitações

- A documentação não inclui senhas. As permissões da Fase 2 são tratadas por `05_criar_usuarios_e_permissoes.sql`, que deve ser conferido na entrega.
- **Não publique** dump/backup de banco, credenciais, arquivos de configuração com segredos nem dados pessoais reais.
- O backup do PostgreSQL foi restaurado e conferido em um segundo banco, com retorno `0`; isso **não equivale** a uma execução completa do ETL desde CSVs em um banco novo.
- A importação `staging` em banco isolado foi reproduzida; as cargas dimensionais e da fato nesse ambiente exigem validação final.
- Antes de usar o projeto em outra máquina, revise caminhos locais, permissões, encoding e nomes do banco.

## 9. Autor e contexto acadêmico

**Wildson dos Anjos Felipe**  
Técnico em Ciência de Dados — Escola do Futuro do Estado de Goiás Luiz Rassi  
Componente: Armazenamento, manipulação e transformação de dados  
Professor: Cláudio Neves  
**Ano:** 2026

---

*O repositório apresenta o desenvolvimento acadêmico e suas evidências. Dados e resultados referem-se à base utilizada no projeto; não representam uma operação comercial real.*
