# Projeto LojaTudo — Etapa 37: revisão técnica integrada dos scripts estruturais e do DBeaver

**Data de elaboração:** 03/12/2026  
**Fontes:** `Scripts_Estruturais.zip` (sete arquivos) e `scripts_dbeaver_recuperados.zip` (69 arquivos), ambos enviados nesta conversa.  
**Método:** inspeção estática e comparação dos arquivos. **Não foi realizada execução de SQL em PostgreSQL nesta etapa.**

## 1. Inventário validado

| Conjunto | Total | Com conteúdo | Observação |
|---|---:|---:|---|
| Estrutura oficial (`00` a `06`) | 7 | 7 | Definições de banco, schemas, staging, modelo estrela, roles e auditorias |
| Histórico DBeaver | 69 | 68 | `Script-68.sql` vazio |

Os dados originais e o dump PostgreSQL não estão nesses dois ZIPs e devem permanecer como fontes externas à revisão dos scripts.

## 2. Avaliação individual dos sete scripts

### `00_verificar_ambiente.sql`
Consulta informativa que mostra banco, usuário, schema, versão do servidor e existência do banco `lojatudo_dw_v2`. Não altera dados. O comentário indica execução inicial no banco `postgres`.

### `01_criar_banco.sql`
Usa `CREATE DATABASE lojatudo_dw_v2 WITH ENCODING 'UTF8';`, válido para implantação **apenas quando o banco ainda não existe**. Como não há `IF NOT EXISTS` para banco, repetir no servidor existente produzirá erro. `CREATE DATABASE` deve ser executado fora de um bloco de transação, em conexão administrativa.

### `02_criar_schemas.sql`
Cria `staging` e `dw` com `CREATE SCHEMA IF NOT EXISTS` após verificar explicitamente que `current_database() = 'lojatudo_dw_v2'`. Protege contra execução acidental em banco diferente, mas exigiria adaptação do nome para uma reprodução sob outro banco.

### `03_criar_tabelas_staging.sql`
Define cinco tabelas (`clientes`, `funcionarios`, `produtos`, `pedidos`, `itens_pedido`) e mantém os campos como `TEXT`, coerente com a heterogeneidade de datas e valores dos CSVs. Usa `CREATE TABLE` sem `IF NOT EXISTS`: executar em banco que já possui as tabelas gerará erros. Não contém importação ou tratamento de dados.

### `04_criar_modelo_estrela_dw.sql`
**A estrutura principal está presente e completa, ao contrário de `Script-6.sql` do histórico.** Cria `dim_tempo`, `dim_cliente`, `dim_produto`, `dim_funcionario` e `fato_vendas`; contém 4 chaves estrangeiras, integridade por checks e chaves substitutas `IDENTITY` onde cabível. Uma linha na fato corresponde a um item do pedido. Os tipos monetários são `NUMERIC`. A dimensão `dim_funcionario` admite ID de origem nulo para o registro técnico. A sintaxe não foi executada nesta inspeção; a existência do modelo foi confirmada anteriormente nas capturas do banco.

### `05_criar_usuarios_e_permissoes.sql`
Cria roles `user_etl` e `user_analista` se ainda não existirem, concede permissões por schema, tabelas e sequências e define privilégios futuros para objetos criados pelo usuário `postgres`. Não há senha hardcoded neste arquivo. **As roles são globais e não vêm automaticamente em um `pg_dump` de banco individual**. O script fixa `lojatudo_dw_v2` e, para outro banco, precisa de adaptação cuidadosa.

### `06_auditar_fase2.sql`
Reúne consulta das tabelas, verificação de 4 FKs, conferência de usuários e contagens do DW. O comentário “fase 2 ainda não exige carga” descreve o estado inicial da fase 2, não a situação atual: o banco já foi carregado e validado. As consultas são somente leitura.

## 3. Comparação com os scripts históricos

**Problema resolvido:** `Script-6.sql` tem DDL incompleto de `dw.dim_cliente` e um fechamento de `CREATE TABLE` fora do lugar. O canônico `04_criar_modelo_estrela_dw.sql` possui o modelo completo, de modo que deve ser a referência de estrutura. **Não executar o antigo `Script-6.sql`**.

**Lacuna importante:** os sete scripts estruturais e os arquivos do histórico inspecionados não trazem comandos de importação dos cinco CSVs (`COPY`, `\copy` ou `INSERT INTO staging...`). Assim, a reconstrução do banco ainda depende do procedimento manual de importação ou de um roteiro a ser criado e testado.

**Dependência ETL:** `Script-25.sql` insere um funcionário técnico (`Sem funcionário associado`) se estiver ausente. `Script-48.sql` faz `CROSS JOIN` com esse registro, portanto ele deve existir exatamente uma vez antes da carga da fato. O script factual faz `ON CONFLICT DO UPDATE` e depende das dimensões preenchidas.

**Padronização de categorias:** `Script-38.sql` já normaliza várias categorias, mas a categoria `Casa & Cozinha` ainda pode precisar de `Script-40.sql`. Reexecutar a dimensão após a correção pode alterar esses valores e exigir reaplicação.

**Padronização de canais:** `Script-48.sql` grava o valor de canal conforme a origem com `TRIM`, enquanto `Script-58.sql` mapeia diferenças de capitalização e acentuação para Site/Aplicativo/WhatsApp/Loja Física. A padronização deve ser garantida *depois* de toda carga da fato ou incorporada à própria transformação.

**Duplicidade:** `Script-61.sql` e `Script-62.sql` são idênticos. Uma única versão é suficiente na seleção final; preservar ambas no histórico.

**Risco de reexecução:** `03` e `04` não foram feitos para operar sobre tabelas existentes; `01` não deve criar novamente o banco e as cargas com `ON CONFLICT` não são totalmente reprodutíveis em relação às normalizações posteriores se executadas fora de ordem.

## 4. Conferência do conteúdo do banco (evidências anteriores)

As capturas mostradas pelo usuário, referentes ao banco original e ao backup restaurado, documentam:

| Indicador | Resultado registrado |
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
| Valor bruto (todos os status) | R$ 975.642,10 |
| Faturamento concluído | R$ 885.537,71 |
| Cálculos incorretos | 0 |
| Registros inválidos | 0 |
| `pg_restore` | código de retorno 0 |

Esses indicadores são **evidências históricas fornecidas em capturas**; não foram medidos novamente nesta revisão dos ZIPs.

## 5. Conclusão e aptidão para entrega

**Aptidão atual:** scripts recuperados e preservados, modelo estrutural canônico identificado, backup e restauração anteriormente validados. **Ainda não é correto declarar o repositório reproduzível do zero sem registrar e testar o passo de importação `staging` e a ordem ETL integral.**

### Próximas correções recomendadas

1. Documentar os cinco CSVs e o método de importação (`;`, UTF-8, primeira linha de cabeçalho).
2. Definir uma sequência segura em banco novo (mantendo o original intacto).
3. Consolidar as normalizações de categoria e canal nos scripts de carga.
4. Manter o modelo `04` como canônico; classificar `Script-6.sql` apenas como histórico defeituoso.
5. Escrever README final do GitHub e relatório técnico com base nos resultados comprovados, sem inventar métricas.
6. Inspecionar os arquivos completos para segredos e dados privados antes de torná-los públicos; a ausência de `PASSWORD` nos scripts não é auditoria de todo o projeto.
