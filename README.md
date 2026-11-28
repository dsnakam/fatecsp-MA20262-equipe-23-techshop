# 🛒 TechShop Brasil — Do Excel ao Power BI

![Excel](https://img.shields.io/badge/Excel-Power%20Query%20%2B%20Power%20Pivot-217346?logo=microsoftexcel&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-SQL-003B57?logo=sqlite&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-DAX-F2C811?logo=powerbi&logoColor=black)
![Modelo](https://img.shields.io/badge/Modelo-Star%20Schema-5C2D91)
![Status](https://img.shields.io/badge/Projeto-acad%C3%AAmico-success)

Projeto evolutivo da disciplina **Microinformática Aplicada (ILP590)**, do curso de **Análise e Desenvolvimento de Sistemas** da **FATEC São Paulo** (2º semestre de 2026, Equipe 23).

A **TechShop Brasil** é um marketplace **fictício** com três lojistas parceiros. O projeto percorre todo o ciclo de dados, do arquivo bruto ao dashboard, para responder uma pergunta de negócio central: **quais lojistas ultrapassam o limite contratual de cancelamentos e devoluções, e em quais meses?**

> ⚠️ Todos os dados deste repositório são **100% simulados** e foram criados apenas para fins didáticos.

---

## 📑 Sumário

- [Visão geral do pipeline](#-visão-geral-do-pipeline)
- [Dados de referência](#-dados-de-referência)
- [Perguntas de negócio (C1–C5)](#-perguntas-de-negócio-c1c5)
- [Dashboard no Power BI](#-dashboard-no-power-bi)
- [Modelo de dados e DAX](#-modelo-de-dados-e-dax)
- [Banco de dados SQLite](#️-banco-de-dados-sqlite)
- [Validação e conferência](#-validação-e-conferência)
- [Estrutura do repositório](#-estrutura-do-repositório)
- [Como reproduzir](#️-como-reproduzir)
- [Equipe](#-equipe)

---

## 🔄 Visão geral do pipeline

O projeto foi construído em etapas, cada uma com sua pasta, seu README e suas evidências em `MA2026-projeto-pratico/MA2026-entrega-parcial/`.

| Etapa | Pasta | O que foi feito |
|:--:|---|---|
| **1** | [`01-excel`](MA2026-projeto-pratico/MA2026-entrega-parcial/01-excel) | Excel avançado: abas `Bruto`, `Tratado`, `Cadastros` e `Auditoria`, com fórmulas (`PROCX`/`XLOOKUP`), cadastros e rastreabilidade de cada linha original. |
| **2** | [`02-powerquery`](MA2026-projeto-pratico/MA2026-entrega-parcial/02-powerquery) | Power Query: consolida os 3 arquivos de pedidos, separa os registros **rejeitados** (inválidos, sem cadastro, duplicados) e gera tabelas de conferência. Scripts M em `scripts_m/`. |
| **3** | [`03-powerpivot`](MA2026-projeto-pratico/MA2026-entrega-parcial/03-powerpivot) | Power Pivot: Modelo de Dados com 7 tabelas e 6 relacionamentos, 25 medidas DAX, 5 Tabelas Dinâmicas e conferências com `VALORCUBO`. |
| **4** | [`04-documentacao`](MA2026-projeto-pratico/MA2026-entrega-parcial/04-documentacao) | Proposta técnica, dicionário de dados, regras de tratamento, relatório de testes e guia de ativação no Excel. |
| **5** | [`05-sql`](MA2026-projeto-pratico/MA2026-entrega-parcial/05-sql) | Banco **SQLite** com staging, tabelas operacionais e 5 *views* analíticas; consultas C1–C5 e conferências K1–K5. |
| **6** | [`06-powerbi-dashboard`](MA2026-projeto-pratico/MA2026-entrega-parcial/06-powerbi-dashboard) | Dashboard em Power BI conectado ao SQLite via ODBC, com tema próprio e medidas DAX. |

As fontes originais ficam em [`dados_brutos/`](MA2026-projeto-pratico/dados_brutos) e **não são alteradas**: todo tratamento acontece nas etapas seguintes.

---

## 📊 Dados de referência

Período analisado: **1º semestre de 2026** (01/01 a 30/06, 181 dias).

| Indicador | Valor |
|---|---:|
| Registros brutos lidos | 507 |
| Pedidos aceitos / rejeitados | 474 / 33 |
| Concluídos / cancelados / devolvidos | 337 / 73 / 64 |
| Produtos / lojistas | 24 / 3 |
| Valor bruto dos pedidos aceitos | R$ 173.876,07 |
| Valor líquido dos pedidos aceitos | R$ 168.696,68 |
| Valor afetado (cancelados + devolvidos) | R$ 50.979,64 |

**Lojistas:** TechNova Oficial (L01), ByteMax Shop (L02) e Conecta Store (L03).
**Canais de venda:** Aplicativo, Marketplace e Site.

---

## 🎯 Perguntas de negócio (C1–C5)

| # | Tema | Pergunta |
|:--:|---|---|
| **C1** | Produtos líderes | Quais são os 10 produtos com maior faturamento no 1º semestre de 2026, e quantos itens cada um vendeu? |
| **C2** | Devoluções vs. limite | Qual o faturamento, o valor devolvido e o % de devolução de cada lojista por mês, comparado ao limite do contrato? |
| **C3** | Desempenho por canal | Qual a quantidade de cupons, o faturamento e o ticket médio de cada lojista por canal? |
| **C4** | Estouro de limite | Quais lojistas e meses ultrapassaram o limite de devolução (incluindo meses sem pedidos)? |
| **C5** | Canal principal | Qual o canal com maior participação no faturamento de cada lojista? |

---

## 📈 Dashboard no Power BI

O relatório [`Techshop_Dashboard.pbix`](MA2026-projeto-pratico/MA2026-entrega-parcial/06-powerbi-dashboard/Techshop_Dashboard.pbix) (versão em PDF: [`Techshop_Dashboard.pdf`](MA2026-projeto-pratico/MA2026-entrega-parcial/06-powerbi-dashboard/Techshop_Dashboard.pdf)) tem navegação própria no topo e botão **Limpar todas as segmentações**.

![Visão Executiva](MA2026-projeto-pratico/MA2026-entrega-parcial/06-powerbi-dashboard/evidencias/p1_visao.png)
*Visão Executiva: KPIs, evolução mensal, desempenho por canal (C3) e matriz de meses acima do limite (C4).*

![Produtos e Canais](MA2026-projeto-pratico/MA2026-entrega-parcial/06-powerbi-dashboard/evidencias/p3_devolucoes.png)
*Produtos & Canais: participação por canal (C5), Top 10 produtos (C1), margem × faturamento e treemap por categoria.*

| Página | Objetivo | Consultas |
|---|---|---|
| **Visão Executiva** | Panorama de faturamento, ticket médio, cupons, margem e % de devolução; evolução mensal e lojistas acima do limite. | C2, C3, C4 |
| **Produtos & Canais** | Ranking de produtos, rentabilidade, composição por categoria e participação de cada canal por lojista. | C1, C5 |
| **Devoluções & Limites** | Vendas líquidas vs. devolvidas, evolução das devoluções e auditoria de limites por lojista. | C2, C4 |
| **Detalhe do Lojista** | *Drill-through*: KPIs e desempenho por canal de um lojista específico. | C3 |
| **Conferência** | Medidas de auditoria do modelo (diferenças, linhas e órfãos), que devem ser zero. | — |
| **Dica Lojista** *(oculta)* | *Tooltip* 320×240 exibido ao passar o mouse sobre um lojista. | — |

### Decisões de projeto

- **Segmentações sincronizadas:** filtros de `Mês` e `Canal` da Visão Executiva propagam para as demais páginas.
- **Interações cruzadas controladas:** visuais de categoria e lojista usam *Filtrar* (e não *Realçar*); a matriz mensal não filtra o gráfico de linhas, para preservar a série completa.
- **Semântica de cores:** azul (`#2F6DB5`) para receita e vendas efetivas; vermelho/terracota (`#B5452B`) reservado para devoluções e estouro de limite. O tema está em [`tema/tema_techshop.json`](MA2026-projeto-pratico/MA2026-entrega-parcial/06-powerbi-dashboard/tema/tema_techshop.json).
- **Estado inicial:** arquivo salvo com todas as segmentações em *"Selecionar tudo"*, páginas auxiliares ocultas e gráfico temporal no nível de mês.

---

## 🧱 Modelo de dados e DAX

O modelo segue o **esquema estrela**, com relacionamentos `1:*` de filtro único, das dimensões para as tabelas fato. As medidas ficam isoladas na tabela `_Medidas`.

```mermaid
erDiagram
    dim_lojista ||--o{ fato_vendas : cod_lojista
    dim_produto ||--o{ fato_vendas : cod_produto
    dim_tempo   ||--o{ fato_vendas : data
    dim_lojista ||--o{ fato_metas  : cod_lojista
    dim_tempo   ||--o{ fato_metas  : periodo
```

- **`fato_vendas`**: uma linha por item de pedido (valor, desconto, custo, canal, pagamento, **status** e turno).
- **`fato_metas`**: uma linha por lojista e mês, com `limite_cancelamento` e `limite_devolucao`.
- Devoluções não têm tabela própria: são identificadas pelo `status` em `fato_vendas`.

Diagrama original do Power BI: [`docs/diagrama_modelo.png`](MA2026-projeto-pratico/MA2026-entrega-parcial/06-powerbi-dashboard/docs/diagrama_modelo.png).

### Medidas principais

```dax
Faturamento =
SUMX ( fato_vendas, fato_vendas[quantidade] * fato_vendas[valor_unit] - fato_vendas[desconto] )

Faturamento Bruto =
SUMX ( fato_vendas, fato_vendas[quantidade] * fato_vendas[valor_unit] )

Faturamento Válido =
CALCULATE ( SUM ( fato_vendas[valor_liquido] ),
            NOT ( fato_vendas[status] IN { "Cancelado", "Devolvido" } ) )

Qtd Cupons = DISTINCTCOUNT ( fato_vendas[id_cupom] )

Qtd Itens = SUM ( fato_vendas[quantidade] )

Ticket Médio = DIVIDE ( [Faturamento], [Qtd Cupons] )

Itens por Cupom = DIVIDE ( [Qtd Itens], [Qtd Cupons] )

Vendas Líquidas = [Faturamento] - [Valor Devolvido]
```

O arquivo completo está em [`dax/medidas_finais.dax`](MA2026-projeto-pratico/MA2026-entrega-parcial/06-powerbi-dashboard/dax/medidas_finais.dax).

---

## 🗄️ Banco de dados SQLite

O banco [`techshop.db`](MA2026-projeto-pratico/MA2026-entrega-parcial/05-sql/techshop.db) é organizado em três camadas:

| Camada | Objetos |
|---|---|
| **Staging** | `stg_pedidos`, `stg_produto`, `stg_lojista`, `stg_metas` |
| **Operacional** | `cupom`, `item_cupom`, `produto`, `lojista`, `meta_mensal`, `calendario`, `clima_diario` |
| **Views analíticas** | `dim_lojista`, `dim_produto`, `dim_tempo`, `fato_vendas`, `fato_metas` |

| Script | Função |
|---|---|
| [`techshop_ddl.sql`](MA2026-projeto-pratico/MA2026-entrega-parcial/05-sql/techshop_ddl.sql) | Criação das tabelas |
| [`techshop_carga.sql`](MA2026-projeto-pratico/MA2026-entrega-parcial/05-sql/techshop_carga.sql) | Carga a partir do staging (pode ser reexecutado) |
| [`techshop_views.sql`](MA2026-projeto-pratico/MA2026-entrega-parcial/05-sql/techshop_views.sql) | Views consumidas pelo Power BI |
| [`techshop_consultas.sql`](MA2026-projeto-pratico/MA2026-entrega-parcial/05-sql/techshop_consultas.sql) | Consultas C1–C5 |
| [`techshop_conferencia.sql`](MA2026-projeto-pratico/MA2026-entrega-parcial/05-sql/techshop_conferencia.sql) | Conferências K1–K5 |

Os resultados das consultas estão em [`05-sql/evidencias/`](MA2026-projeto-pratico/MA2026-entrega-parcial/05-sql/evidencias) (um CSV por consulta).

---

## ✅ Validação e conferência

**No SQL (K1–K5):** batimento entre staging e tabelas definitivas, integridade referencial (`PRAGMA foreign_key_check`), busca de registros órfãos (zero ocorrências) e indicadores por lojista e da rede.

**No Power BI:** a página **Conferência** exibe diferença de faturamento, contagem de linhas e vendas sem data, lojista ou produto.

![Conferência](MA2026-projeto-pratico/MA2026-entrega-parcial/06-powerbi-dashboard/evidencias/conferencia.png)

### Batimento SQL × Power BI

| Item | SQL (`techshop.db`) | Power BI | Status |
|---|---|---|:--:|
| Cupons (todos os status) | 474 | 474 | ✅ |
| Faturamento bruto | R$ 173.876,07 | R$ 173.876,07 | ✅ |
| Faturamento líquido | R$ 168.696,68 | R$ 168.696,68 | ✅ |
| Custo total | R$ 108.832,00 | R$ 108.832,00 | ✅ |
| Linhas em `fato_metas` | 18 | 18 | ✅ |
| Vendas sem data / lojista / produto | 0 | 0 | ✅ |
| **C1** Top 10 produtos | `c1_ranking.csv` | Top 10 da página Produtos & Canais | ⚠️ Revisar: os escopos de status parecem diferentes |
| **C2–C5** | `c2` a `c5` em `evidencias/` | Visuais correspondentes | ⏳ A conferir |

> 💡 O indicador K4 do SQL considera **só pedidos concluídos** (337 cupons, R$ 117.717,04 líquidos), enquanto o Power BI soma **todos os status** (474 cupons). Ao comparar as consultas com o dashboard, confira se o filtro de status é o mesmo nos dois lados.

---

## 📁 Estrutura do repositório

```text
.
├── README.md
└── MA2026-projeto-pratico/
    ├── README.md                       # Totais de referência e entregas das etapas 1–3
    ├── dados_brutos/                   # Fontes simuladas (não alterar)
    │   ├── pedidos/                    # pedidos_L01/L02/L03_SIMULADO.xlsx
    │   ├── cadastro_produtos_SIMULADO.xlsx
    │   ├── cadastro_lojistas_e_regioes_SIMULADO.xlsx
    │   └── metas_qualidade_SIMULADO.xlsx
    └── MA2026-entrega-parcial/
        ├── 01-excel/                   # TechShop_01_Excel.xlsx
        ├── 02-powerquery/              # .xlsx, scripts_m/, dados_limpos/, evidencias/
        ├── 03-powerpivot/              # .xlsx, dax/, docs/, scripts_m/, evidencias/
        ├── 04-documentacao/            # Proposta, dicionário, regras, testes, guia de ativação
        ├── 05-sql/                     # techshop.db, scripts .sql, csv/, evidencias/
        └── 06-powerbi-dashboard/       # .pbix, .pdf, dax/, m/, tema/, docs/, evidencias/
```

---

## ▶️ Como reproduzir

### Excel (etapas 1 a 3)

1. Clone o repositório e mantenha a estrutura de pastas.
2. Abra os arquivos no **Excel Desktop** (Power Query e Power Pivot exigem a versão para Windows).
3. Ajuste os parâmetros de caminho das fontes. O passo a passo está em [`GUIA_ATIVACAO_NO_EXCEL.md`](MA2026-projeto-pratico/MA2026-entrega-parcial/04-documentacao/GUIA_ATIVACAO_NO_EXCEL.md), e o script [`Atualizar_Caminhos_TechShop.ps1`](MA2026-projeto-pratico/MA2026-entrega-parcial/04-documentacao/Atualizar_Caminhos_TechShop.ps1) automatiza essa troca.
4. Execute **Atualizar Tudo** primeiro na Etapa 2 e depois na Etapa 3.
5. Validação esperada: 507 lidos = 474 aceitos + 33 rejeitados.

### SQL

Abra `05-sql/techshop.db` no [DB Browser for SQLite](https://sqlitebrowser.org/) e execute as consultas de `techshop_consultas.sql`.

### Power BI

1. Instale o **SQLite3 ODBC Driver** e crie um DSN apontando para `techshop.db`.
2. Abra `Techshop_Dashboard.pbix` no **Power BI Desktop**.
3. Ajuste o parâmetro `pConexaoODBC` para o seu DSN e atualize os dados (modo *Import*).

---

## 👥 Equipe

**Equipe 23 — Microinformática Aplicada, FATEC-SP (2026/2)**

- Daniel dos Santos Nakamura ([@dsnakam](https://github.com/dsnakam))
- Fabiano Lopes Neves
- Rafael Surasak Merkle

---

## 📄 Licença

Projeto acadêmico, sem fins comerciais. Todos os dados são fictícios.
