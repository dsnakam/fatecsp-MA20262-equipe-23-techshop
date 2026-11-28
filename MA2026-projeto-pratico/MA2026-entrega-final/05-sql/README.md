# 🗄️ TechShop — Banco de Dados SQLite

![SQLite](https://img.shields.io/badge/SQLite-SQL-003B57?logo=sqlite&logoColor=white)
![DB Browser](https://img.shields.io/badge/DB%20Browser-for%20SQLite-4B9CD3)
![ODBC](https://img.shields.io/badge/ODBC-Power%20BI-F2C811?logo=powerbi&logoColor=black)
![Dados](https://img.shields.io/badge/Dados-fict%C3%ADcios-lightgrey)

Etapa 5 do projeto da disciplina **Microinformática Aplicada (ILP590)**, do curso de **Análise e Desenvolvimento de Sistemas** da **FATEC São Paulo** (2º semestre de 2026).

O banco organiza as vendas simuladas da **TechShop** (marketplace com três lojistas) no **1º semestre de 2026**. Ele recebe os dados tratados nas etapas de Excel e Power Query, valida a consistência, responde às perguntas de negócio **C1 a C5** e entrega cinco *views* analíticas para o [dashboard do Power BI](../06-powerbi-dashboard).

> ⚠️ Todos os dados são **fictícios** e foram criados apenas para fins didáticos.

```mermaid
flowchart LR
    A["CSVs tratados<br/>(Etapa 2)"] --> B["Staging<br/>stg_*"]
    B --> C["Tabelas<br/>operacionais"]
    C --> D["Views<br/>analíticas"]
    D --> E["Power BI<br/>via ODBC"]
```

---

## 🛠️ Tecnologias

- **SQLite**: criação e armazenamento do banco (`techshop.db`).
- **DB Browser for SQLite**: administração do banco e execução das consultas.
- **SQL**: carga, transformação, consultas, conferências e *views*.
- **ODBC (SQLite3 ODBC Driver)**: conexão entre o banco e o Power BI.

---

## 🧱 Estrutura do banco

O banco tem **4 tabelas de staging**, **7 tabelas operacionais** e **5 views analíticas**.

### Staging

Recebem os dados de origem (arquivos de [`csv/`](csv)) antes da transformação.

| Tabela | Linhas | Conteúdo |
|---|--:|---|
| `stg_pedidos` | 474 | Pedidos aceitos na Etapa 2 (os 33 rejeitados ficam de fora) |
| `stg_produto` | 24 | Cadastro de produtos |
| `stg_lojista` | 3 | Cadastro de lojistas |
| `stg_metas` | 18 | Limites mensais de cancelamento e devolução |

### Tabelas operacionais

| Tabela | Linhas | Conteúdo |
|---|--:|---|
| `lojista` | 3 | TechNova Oficial (São Paulo), ByteMax Shop (Rio de Janeiro) e Conecta Store (Belo Horizonte) |
| `produto` | 24 | Produtos, categorias, preço de referência e custo |
| `calendario` | 181 | Um dia por linha, de 01/01/2026 a 30/06/2026 |
| `cupom` | 474 | Pedidos: lojista, data, hora, canal e status |
| `item_cupom` | 474 | Itens dos pedidos: produto, quantidade, valor unitário e desconto |
| `meta_mensal` | 18 | Limites mensais de cancelamento e devolução por lojista |
| `clima_diario` | 9 | Tabela herdada do modelo de referência, sem uso nas consultas (veja [Observações](#-observações)) |

```mermaid
erDiagram
    lojista     ||--o{ cupom       : cod_lojista
    calendario  ||--o{ cupom       : data_pedidos
    cupom       ||--|{ item_cupom  : id_cupom
    produto     ||--o{ item_cupom  : cod_produto
    lojista     ||--o{ meta_mensal : cod_lojista
```

Há **5 chaves estrangeiras** e **4 índices** (`ix_cupom_lojista_data`, `ix_cupom_data`, `ix_item_produto` e `ix_calendario_mes`). O banco usa `PRAGMA foreign_keys = ON`.

### Views analíticas

| View | Linhas | Grão | Finalidade |
|---|--:|---|---|
| `fato_vendas` | 474 | Um item de pedido | Quantidade, valores bruto e líquido, desconto, custo, canal, **status** e turno (manhã, tarde ou noite) |
| `fato_metas` | 18 | Um lojista em um mês | Limites de cancelamento e devolução |
| `dim_lojista` | 3 | Um lojista | Dimensão de lojistas |
| `dim_produto` | 24 | Um produto | Dimensão de produtos |
| `dim_tempo` | 181 | Um dia | Ano, mês, trimestre, dia da semana, fim de semana e feriado |

---

## 📜 Scripts

| Arquivo | Função |
|---|---|
| [`techshop_ddl.sql`](techshop_ddl.sql) | Cria tabelas, chaves estrangeiras e índices |
| [`techshop_carga.sql`](techshop_carga.sql) | Carrega as tabelas operacionais a partir do staging (pode ser reexecutado, pois esvazia as tabelas antes) |
| [`techshop_views.sql`](techshop_views.sql) | Cria as 5 views consumidas pelo Power BI |
| [`techshop_consultas.sql`](techshop_consultas.sql) | Consultas C1 a C5 |
| [`techshop_conferencia.sql`](techshop_conferencia.sql) | Conferências K1 a K5 |
| [`techshop_SIMULADO.sql`](techshop_SIMULADO.sql) | Carga provisória de temperaturas inventadas em `clima_diario` (não é usada pelas consultas) |

Pastas: [`csv/`](csv) tem os arquivos de origem do staging, e [`evidencias/`](evidencias) tem o resultado de cada consulta em CSV.

---

## 🎯 Consultas analíticas (C1 a C5)

| # | Pergunta | Resultado |
|:--:|---|---|
| **C1** | Quais são os 10 produtos com maior faturamento no 1º semestre de 2026? | Líder: Tablet 10 Polegadas, com 26 itens e R$ 30.629,27 ([`c1_ranking.csv`](evidencias/c1_ranking.csv)) |
| **C2** | Qual o faturamento, o valor devolvido e o % de devolução de cada lojista por mês, comparado ao limite? | 18 linhas, uma por lojista e mês ([`c2_meta.csv`](evidencias/c2_meta.csv)) |
| **C3** | Qual a quantidade de cupons, o faturamento e o ticket médio de cada lojista por canal? | 9 linhas, 3 lojistas × 3 canais ([`c3_ticket.csv`](evidencias/c3_ticket.csv)) |
| **C4** | Quais lojistas e meses ultrapassaram o limite de devolução? | 14 dos 18 lojistas-mês: L01 em 4, L02 em 6 e L03 em 4 ([`c4_devolucao.csv`](evidencias/c4_devolucao.csv)) |
| **C5** | Qual o canal de maior faturamento de cada lojista? | TechNova → Aplicativo (38,13%), ByteMax → Site (34,41%), Conecta → Site (44,67%) ([`c5_filial.csv`](evidencias/c5_filial.csv)) |

**Regras de status:**

- **C1, C3 e C5** consideram **todos os pedidos** (concluídos, cancelados e devolvidos).
- **C2 e C4** calculam o faturamento só com pedidos **concluídos** e o valor devolvido só com pedidos **devolvidos**. O **% de devolução** é `valor devolvido ÷ faturamento dos concluídos`, comparado ao limite de `meta_mensal`. O Power BI usa a mesma regra.

---

## ✅ Conferência e validação

As cinco conferências estão em [`techshop_conferencia.sql`](techshop_conferencia.sql).

| Conferência | O que verifica | Resultado |
|---|---|---|
| **K1** | Batimento entre staging e tabelas definitivas: registros, itens, valores financeiros, produtos, lojistas e metas | Reconciliado após os ajustes de carga e conversão dos valores monetários |
| **K2** | Integridade referencial (`PRAGMA foreign_key_check`) | Sem ocorrências |
| **K3** | Registros órfãos: itens sem cupom ou produto, cupons sem lojista ou fora do calendário, cupons sem itens e metas sem lojista | Zero ocorrências |
| **K4** | Indicadores da rede, considerando só pedidos **concluídos** | Veja abaixo |
| **K5** | Ticket médio, itens por cupom e margem bruta | Veja abaixo |

| Indicador (pedidos concluídos) | Valor |
|---|--:|
| Faturamento bruto | R$ 121.218,40 |
| Faturamento líquido | R$ 117.717,04 |
| Cupons | 337 |
| Custo total | R$ 76.022,50 |
| Ticket médio | R$ 349,31 |
| Itens por cupom | 1,34 |
| Margem bruta | 35,4% |

> 💡 K4 e K5 consideram só pedidos concluídos. No Power BI, o `Faturamento` e o ticket médio somam **todos os status** (474 cupons, R$ 168.696,68 líquidos e ticket de R$ 355,90), por isso os valores são diferentes. O batimento completo está no [README do dashboard](../06-powerbi-dashboard).

---

## 🔌 Integração com o Power BI

- **Conexão:** ODBC, com o *SQLite3 ODBC Driver* e um DSN apontando para `techshop.db`.
- **Modo:** *Import*. Os dados são copiados para o `.pbix`, que abre sem conexão ativa com o banco.
- **Parâmetro:** as consultas do Power Query usam `pConexaoODBC` para apontar para o DSN.
- **Importação:** somente as 5 views (`dim_lojista`, `dim_produto`, `dim_tempo`, `fato_vendas` e `fato_metas`). Staging e tabelas operacionais não são importados.
- **Tipos:** datas, horários e valores numéricos são conferidos e convertidos no Power Query.
- **Relacionamentos** (muitos para um, filtro único, das dimensões para os fatos):

| Fato | Coluna | Dimensão | Coluna |
|---|---|---|---|
| `fato_vendas` | `cod_lojista` | `dim_lojista` | `cod_lojista` |
| `fato_vendas` | `cod_produto` | `dim_produto` | `cod_produto` |
| `fato_vendas` | `data` | `dim_tempo` | `data` |
| `fato_metas` | `cod_lojista` | `dim_lojista` | `cod_lojista` |

`fato_metas` também se relaciona com `dim_tempo`; veja o [diagrama do modelo](../06-powerbi-dashboard/docs/diagrama_modelo.png). As medidas DAX estão documentadas no [README do dashboard](../06-powerbi-dashboard).

---

## ▶️ Como usar

**Só consultar:** abra `techshop.db` no [DB Browser for SQLite](https://sqlitebrowser.org/) e execute as consultas de `techshop_consultas.sql`.

**Recriar o banco do zero:**

1. Execute `techshop_ddl.sql`.
2. Importe os arquivos de `csv/` para as tabelas de staging (`fPedidos.csv` → `stg_pedidos`, `fProduto.csv` → `stg_produto`, `fLojista.csv` → `stg_lojista` e `fMetas.csv` → `stg_metas`).
3. Execute `techshop_carga.sql`.
4. Execute `techshop_views.sql`.
5. Execute `techshop_consultas.sql` e `techshop_conferencia.sql`.

---

## 📝 Observações

- **Pedidos rejeitados:** os 33 registros rejeitados na Etapa 2 não entram no banco (veja [`02-powerquery`](../02-powerquery)).
