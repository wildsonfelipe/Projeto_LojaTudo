# Guia técnico do ETL — Projeto LojaTudo

**Fase 3 — Extração, Transformação e Carga (ETL)**  
**Ambiente:** PostgreSQL 19 / DBeaver / PowerShell / `psql`  
**Autor:** Wildson dos Anjos Felipe — 2026  
**Objetivo:** descrever, com base nos arquivos produzidos e nas auditorias realizadas, a entrada dos dados, as regras de tratamento, as dependências de carga e a situação de reprodutibilidade do Data Warehouse.

> **Escopo e transparência:** este documento é um **guia técnico**, não um script executável único. O Data Warehouse original foi validado. A importação em banco isolado foi testada; a reprodução completa das cargas e dos tratamentos nesse banco ainda está pendente. Execute modificações apenas em ambiente de teste, nunca diretamente no banco original sem backup e revisão.

## 1. Fonte de dados e inventário

Os dados de entrada são cinco arquivos CSV delimitados por ponto e vírgula (`;`), com cabeçalho e codificação UTF-8.

| Arquivo | Colunas da origem | Registros observados |
|---|---|---:|
| `clientes.csv` | `id_cliente`, `nome_cliente`, `email`, `cidade`, `estado`, `telefone`, `data_cadastro` | 96 |
| `funcionarios.csv` | `id_funcionario`, `nome_funcionario`, `cargo`, `data_admissao`, `ativo` | 15 |
| `produtos.csv` | `id_produto`, `nome_produto`, `categoria`, `preco_lista`, `ativo` | 40 |
| `pedidos.csv` | `id_pedido`, `id_cliente`, `data_pedido`, `status_pedido`, `canal_venda`, `id_funcionario` | 610 |
| `itens_pedido.csv` | `id_item`, `id_pedido`, `id_produto`, `quantidade`, `preco_unitario` | 1.399 |
| **Total** | | **2.160** |

**Origem da evidência:** contagens de `staging` no banco original e no banco de teste, demonstradas nas capturas de execução do projeto.

## 2. Arquitetura e granularidade

```text
CSV (arquivos originais)
        |
        v
staging.clientes, funcionarios, produtos, pedidos, itens_pedido
        |
        | auditoria de contagem / IDs / integridade dos vínculos
        | TRIM, NULLIF, conversão de tipos, datas e status
        v
dw.dim_cliente        dw.dim_produto
          \            /
           \          /
           dw.fato_vendas  <-- 1 registro para cada item de pedido
           /          \
          /            \
dw.dim_tempo          dw.dim_funcionario
        |
        v
Auditorias financeiras e consultas OLAP
```

A tabela `dw.fato_vendas` possui `id_item_origem` único e quatro chaves estrangeiras (`sk_cliente`, `sk_produto`, `sk_tempo`, `sk_funcionario`). Um pedido pode possuir mais de um item; por isso, métricas de pedidos usam `COUNT(DISTINCT id_pedido_origem)`.

O DDL de referência é `01_estrutura_original/04_criar_modelo_estrela_dw.sql`.

## 3. Preparação do ambiente — atenção ao nome do banco

### Banco principal e banco isolado

- Banco original, previamente carregado e auditado: **`lojatudo_dw_v2`**.
- Banco isolado utilizado na reprodução: **`lojatudo_dw_etl_teste`**.
- Também houve teste independente de restauração do backup em outro banco; restauração de dump e reprodução do ETL **são verificações diferentes**.

Os scripts estruturais canônicos `02_criar_schemas.sql`, `03_criar_tabelas_staging.sql` e `04_criar_modelo_estrela_dw.sql` verificam o nome `lojatudo_dw_v2`. **Não execute essas versões diretamente** em `lojatudo_dw_etl_teste`: trabalhe com cópias adaptadas e inspecionadas, mantendo os arquivos originais preservados.

Os scripts `03` e `04` usam `CREATE TABLE` sem `IF NOT EXISTS`, e o `01_criar_banco.sql` cria explicitamente `lojatudo_dw_v2`. Não se destinam à reexecução em bancos já montados ou carregados.

### Cuidados de segurança

- Verifique o resultado de `SELECT current_database(), current_user;` antes de executar qualquer `INSERT`, `UPDATE` ou `CREATE`.
- Não inclua senha em scripts ou commits Git.
- Não execute a importação novamente sobre `staging` preenchido: sem limpeza controlada, os registros seriam duplicados.
- Não rode os scripts selecionados em lote indiscriminadamente: alguns são relatórios, outros alteram registros.

## 4. Extract — carregamento dos CSVs para staging

O schema `staging` preserva os campos como `TEXT`, para receber datas, valores e grafias heterogêneas sem rejeitar prematuramente a linha inteira.

### Caminho A — DBeaver (manual)

1. Conecte-se ao **banco de teste correto**.
2. Localize `staging.clientes` → **Importar dados** → CSV.
3. Configure delimitador `;`, primeira linha como cabeçalho e UTF-8.
4. Confira o mapeamento de colunas e execute a importação.
5. Repita para `funcionarios`, `produtos`, `pedidos` e `itens_pedido`.
6. Execute a auditoria abaixo para comparar as contagens.

### Caminho B — `psql` (utilizado na reprodução isolada)

O arquivo organizado em `06_etl_reproducao/07_importar_csv_staging.sql` usa comandos de importação `\copy` (metacomandos do **psql**, não SQL convencional do DBeaver). Os caminhos relativos dos arquivos exigem executar o `psql` a partir do diretório raiz do pacote, no qual está `05_dados_originais`.

Exemplo de **referência**, apenas para banco novo com `staging` vazio e nomes/pastas já conferidos no Windows PowerShell:

```powershell
Set-Location "C:\Projetos\Loja_tudo_Entrega\LojaTudo_GitHub"

& "C:\Program Files\PostgreSQL\19\bin\psql.exe" `
    -h localhost -p 5432 -U postgres `
    -d lojatudo_dw_etl_teste -X -v ON_ERROR_STOP=1 `
    -f "06_etl_reproducao\07_importar_csv_staging.sql"
```

**Atenção:** este comando é documentação do procedimento; não o execute novamente se o banco de teste já contém os 2.160 registros. Verifique primeiro o nome do banco e o conteúdo do arquivo `07_importar_csv_staging.sql` na sua versão local.

### Auditoria após o Extract

```sql
SELECT 'clientes' AS tabela, COUNT(*) AS registros FROM staging.clientes
UNION ALL
SELECT 'funcionarios', COUNT(*) FROM staging.funcionarios
UNION ALL
SELECT 'produtos', COUNT(*) FROM staging.produtos
UNION ALL
SELECT 'pedidos', COUNT(*) FROM staging.pedidos
UNION ALL
SELECT 'itens_pedido', COUNT(*) FROM staging.itens_pedido;
```

**Resultado obtido no teste isolado:** 96 / 15 / 40 / 610 / 1.399 registros. O teste posterior identificou **0 IDs duplicados ou nulos** nas cinco tabelas e **0 referências ausentes** entre pedidos, clientes, itens e produtos. A verificação separada apontou **341 pedidos sem funcionário informado**.

## 5. Transform — regras de tratamento observadas

| Campo(s) | Regra documentada | Onde aparece |
|---|---|---|
| IDs e textos | `TRIM` para espaços nas extremidades; `NULLIF(..., '')` para valores vazios | Cargas de clientes, funcionários e fato |
| Datas | Reconhecimento de `AAAA-MM-DD`, `AAAA/MM/DD`, `DD-MM-AAAA`, `DD/MM/AAAA`; conversão para `DATE` | `02`, `03`, `06`, `07` |
| Valores monetários | Substituição de vírgula por ponto e conversão para `NUMERIC` | `04`, `07` |
| Indicador `ativo` | `SIM` → verdadeiro; `NÃO`/`NAO` → falso | `03`, `04` |
| Status dos pedidos | Normalização de grafias para `CONCLUÍDO`, `PENDENTE`, `CANCELADO` | `07` |
| Categorias de produtos | Remoção de diferenças de caixa/acentuação e ajustes pontuais de grafia | `04`, `05` |
| Canais de venda | Consolidação de `SITE`, `APLICATIVO`, `WHATSAPP` e `LOJA FÍSICA` | `08` |
| Funcionário ausente | Chave para registro técnico “Sem funcionário associado” | `01`, `07` |
| Cidades | **Padronização aplicada na consulta da Fase 4**, ainda não integrada ao `02_carga_dim_cliente.sql` original | SQL corrigido da Fase 4 |

**Limite técnico importante:** os scripts de transformação verificam principalmente **formatos** de data. Isso não comprova, por si só, a validade de todo valor possível (por exemplo, uma data impossível que corresponda ao padrão textual). Os resultados auditados referem-se à base utilizada no projeto.

### Tratamento dos funcionários não associados

Na origem, **341 pedidos** apresentaram `id_funcionario` vazio. Um único registro técnico foi incluído em `dw.dim_funcionario`, perfazendo **16 funcionários na dimensão (15 reais + 1 técnico)**.

A carga da fato usa `COALESCE(f.sk_funcionario, ft.sk_funcionario)` para preservar esses itens. A auditoria histórica da fato encontrou **799 itens associados ao funcionário técnico**. Não confunda **341 pedidos** com **799 itens**: são granularidades distintas.

### Pendências explícitas para evolução do ETL

1. Incorporar a normalização de **cidades** à carga da `dim_cliente` (a Questão 3 já trata o problema em tempo de consulta).
2. Integrar a correção final das categorias e a padronização dos canais diretamente aos scripts de carga, evitando reintroduzir variantes quando ocorrer uma nova atualização.
3. Testar a sequência completa em um banco descartável até alcançar as contagens e valores financeiros de referência.
4. Opcionalmente criar um único fluxo controlado com logs, checagens e mecanismos de repetição segura, **somente depois** de validar cada etapa.

## 6. Load — ordem de dependências dos SQLs existentes

As consultas com nomes descritivos em `03_consultas_selecionadas/` foram copiadas do histórico DBeaver. **A ordem abaixo é técnica e referencial; não foi homologada como script automatizado de execução única.**

| Sequência de referência | Arquivo existente | Finalidade |
|---:|---|---|
| 1 | `01_registro_funcionario_tecnico.sql` | Garante o funcionário técnico antes da carga da fato |
| 2 | `02_carga_dim_cliente.sql` | Prepara e carrega a dimensão cliente |
| 3 | `03_carga_dim_funcionario.sql` | Prepara e carrega os funcionários da origem |
| 4 | `04_carga_dim_produto.sql` | Prepara e carrega produtos e categorias |
| 5 | `05_padronizar_categoria_produto.sql` | Corrige a variante residual `Casa & Cozinha` |
| 6 | `06_carga_dim_tempo.sql` | Gera o calendário entre a menor e a maior data de pedido |
| 7 | `07_carga_fato_vendas.sql` | Relaciona pedidos, itens e dimensões; calcula `valor_total` |
| 8 | `08_padronizar_canais.sql` | Corrige as variantes de canal de venda **após** carregar a fato |
| 9 | `19_auditoria_contagens.sql`, `21_auditoria_integridade.sql`, `22_auditoria_financeira.sql` | Valida completude, chaves e valores |

**Atenção à reexecução:** `02`, `03`, `04` e `07` utilizam `ON CONFLICT`. Isso permite atualizar linhas por chave de origem, mas **não significa** que toda a cadeia seja idempotente. A reexecução da fato com os dados crus pode reintroduzir grafias de canais que tinham sido padronizadas pelo script `08`. Reaplique a transformação ao final ou, preferencialmente, consolide a regra no próprio `07` após testar.

Os arquivos estruturais originais são mantidos em `01_estrutura_original`; os códigos históricos não devem ser executados como uma lista única. Um SQL histórico que contém DDL incompleto não deve substituir o modelo estrela canônico (`04_criar_modelo_estrela_dw.sql`).

## 7. Verificações pós-carga

### 7.1 Contagens do DW

```sql
SELECT 'dim_cliente' AS tabela, COUNT(*) AS registros FROM dw.dim_cliente
UNION ALL SELECT 'dim_funcionario', COUNT(*) FROM dw.dim_funcionario
UNION ALL SELECT 'dim_produto', COUNT(*) FROM dw.dim_produto
UNION ALL SELECT 'dim_tempo', COUNT(*) FROM dw.dim_tempo
UNION ALL SELECT 'fato_vendas', COUNT(*) FROM dw.fato_vendas;
```

Valores de referência do **banco principal auditado**: 96 clientes, 16 funcionários, 40 produtos, 636 datas e 1.399 itens na fato.

### 7.2 Auditoria financeira de referência

```sql
SELECT
    COUNT(*) AS total_itens,
    COUNT(DISTINCT id_item_origem) AS ids_distintos,
    COUNT(DISTINCT id_pedido_origem) AS pedidos,
    SUM(valor_total) AS valor_bruto,
    COALESCE(SUM(valor_total) FILTER (WHERE status_pedido = 'CONCLUÍDO'), 0)
        AS faturamento_concluido,
    COUNT(*) FILTER (
        WHERE valor_total IS DISTINCT FROM quantidade * preco_unitario
    ) AS calculos_incorretos
FROM dw.fato_vendas;
```

| Indicador auditado | Referência |
|---|---:|
| Itens | 1.399 |
| IDs distintos | 1.399 |
| Pedidos distintos | 610 |
| Valor bruto | R$ 975.642,10 |
| Faturamento concluído | R$ 885.537,71 |
| Cálculos incorretos | 0 |

Outras verificações realizadas: **0 clientes, produtos, datas e funcionários inexistentes** nas referências da fato; **quatro chaves estrangeiras validadas** no modelo estrela. Consulte `21_auditoria_integridade.sql`, `22_auditoria_financeira.sql` e `23_auditoria_fks.sql`.

### 7.3 Atenção a contagens e períodos

`dw.dim_tempo` possui **636 dias de calendário**, do dia **03/01/2025** a **30/09/2026**. Já as consultas de faturamento mensal exibem somente meses com vendas de status `CONCLUÍDO` e, portanto, não substituem a auditoria do calendário inteiro.

## 8. Evidências de reprodução e do backup

| Verificação | Situação documentada |
|---|---|
| Backup do banco original (`pg_dump` custom) | Criado e listado pelo `pg_restore --list` |
| Restauração em banco separado | Concluída com código de retorno `0` |
| Contagens do DW restaurado | Compatíveis com o banco original |
| Auditoria financeira do restaurado | Sem divergências nos cálculos; 0 registros inválidos |
| Banco de teste `lojatudo_dw_etl_teste` | Criado |
| Schemas `staging` e `dw` no teste | Criados |
| Cinco tabelas `staging` no teste | Criadas |
| Importação dos cinco CSVs no teste | Concluída: 2.160 registros |
| Auditoria de IDs e relacionamentos no teste | Concluída nos limites das consultas realizadas |
| Reprodução da carga dimensional/fato no teste | **Ainda não concluída / não validada** |

**Não confundir:** a restauração de um dump já preenchido comprova a recuperação daquele dump; ela **não demonstra** que o pipeline ETL executa integralmente desde os CSVs em um ambiente novo.

## 9. Localização dos arquivos e entregáveis

- [Scripts estruturais](../01_estrutura_original/)
- [Consultas de carga e auditoria](../03_consultas_selecionadas/)
- [Arquivos CSV](../05_dados_originais/)
- [Script de importação em banco isolado](../06_etl_reproducao/)
- [Guia de importação manual](GUIA_IMPORTACAO_CSV.md)
- [Relatório técnico da revisão dos scripts](RELATORIO_ETAPA37.md)
- [Retornar ao README principal](../README.md)

A **Fase 3** solicita arquivos SQL de importação, limpeza e carga. Este guia documenta o processo, mas não substitui a entrega dos comandos `.sql` correspondentes.

## 10. Checklist para uma futura homologação completa

- [x] Preservar os arquivos CSV de origem e os scripts do banco principal
- [x] Validar contagens e relacionamentos no `staging` isolado
- [x] Auditar a dimensão e a fato existentes no banco original
- [x] Testar a restauração do backup em banco separado
- [ ] Integrar a normalização de cidades à carga da dimensão cliente
- [ ] Padronizar categorias e canais dentro dos próprios scripts de carga
- [ ] Reexecutar, do zero e com registro de evidências, toda a cadeia ETL em um ambiente descartável
- [ ] Confirmar que as consultas OLAP e os indicadores do novo DW coincidem com o banco original

---

**Critério de documentação:** resultados registrados são distinguíveis de pendências. Nenhum arquivo original foi alterado para elaborar este guia.
