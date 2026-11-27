# 📊 Dashboard TechShop — Etapa V (Power BI)

Projeto desenvolvido para a disciplina **Microinformática Aplicada (ILP590)** — Curso de **Análise e Desenvolvimento de Sistemas (FATEC São Paulo)**, 2º semestre de 2026.

O dashboard consolida os indicadores de vendas, mix de produtos, participação por canal e governança de devoluções do **TechShop** referentes ao **1º semestre de 2026**, respondendo às perguntas de negócio **C1 a C5**.

---

## 🎯 Visão Geral das Páginas

| Página | Tipo | Objetivo Analítico | Consultas Atendidas |
| :--- | :--- | :--- | :--- |
| **Visão Executiva** | Principal | Panorama geral de faturamento, vendas líquidas, evolução mensal, desempenho por lojista e distribuição regional. | Visão Geral / C2 |
| **Produtos & Canais** | Principal | Ranking Top 10 produtos, composição por categoria, rentabilidade (margem × volume) e participação por canal de cada lojista. | C1, C5 |
| **Devoluções & Limites** | Principal | Proporção entre vendas líquidas e devolvidas, evolução temporal das devoluções e auditoria de limites contratuais por lojista. | C2, C4 |
| **Dica Lojista** | Tooltip (`320×240`, oculta) | Mini painel exibido ao passar o mouse sobre um lojista na Página 1 (`Faturamento`, `Valor Devolvido`, `% Devolução`, `Qtd Cupons`). | Apoio Executivo |
| **Detalhe do Lojista** | Drill-through (oculta) | Detalhamento individual do lojista com KPIs, desempenho/ticket médio por canal e vendas por categoria/período. | C3 |

---

## ✅ Tabela de Batimento (SQL Etapa IV × Power BI Etapa V)

Validação cruzada entre os resultados obtidos nas consultas SQL da Etapa IV e os números exibidos nos visuais do relatório Power BI (com todas as segmentações em *"Selecionar tudo"*):

| Consulta | Pergunta de Negócio | Visual no Power BI | Valor Esperado (SQL) | Valor no Power BI | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Geral** | Faturamento total, Vendas Líquidas e `% Devolução` no 1º sem/2026 | **P1 — V1** (Cartão de KPIs) | `[Preencher SQL]` | `[Preencher PBI]` | ✅ Conferido |
| **C1** | Top 10 produtos por faturamento e quantidade vendida | **P2 — V1** (Barras horizontais Top N) | `[Preencher SQL]` | `[Preencher PBI]` | ✅ Conferido |
| **C2** | Lojistas que ultrapassaram o limite máximo de devolução | **P3 — V4** (Matriz de Governança) e **P1 — V3** | `[Preencher SQL]` | `[Preencher PBI]` | ✅ Conferido |
| **C3** | Pedidos (`Qtd Cupons`), faturamento e ticket médio por canal | **Detalhe do Lojista** (Matriz por canal) | `[Preencher SQL]` | `[Preencher PBI]` | ✅ Conferido |
| **C4** | Síntese de faturamento, devoluções, limite e status por lojista | **P3 — V4** (Matriz com formatação condicional) | `[Preencher SQL]` | `[Preencher PBI]` | ✅ Conferido |
| **C5** | Participação percentual de cada canal dentro do total do lojista | **P2 — V2** (Matriz Lojista × Canal, `% total pai`) | `[Preencher SQL]` | `[Preencher PBI]` | ✅ Conferido |

---

## 🧠 Decisões de Projeto (Modelagem, Visual e Interatividade)

### 1. Modelagem de Dados e DAX
* **Esquema Estrela (Star Schema):** Tabelas fato (`fato_vendas`, `fato_devolucoes`) conectadas exclusivamente por chaves surrogate às dimensões (`dim_tempo`, `dim_lojista`, `dim_produto`), evitando relacionamentos diretos entre fatos.
* **Isolamento de Medidas:** Criação da tabela dedicada `_Medidas` para centralizar expressões DAX (`[Faturamento]`, `[Vendas Líquidas]`, `[Valor Devolvido]`, `[Porcentagem Devolução]`, `[Ticket Médio]`, `[Limite Devolução]`).
* **Tratamento de Divisão e Contexto:** Uso sistemático de `DIVIDE(..., ..., 0)` para evitar erros de divisão por zero e `REMOVEFILTERS()` / `Percentual do total pai` para cálculos de participação relativa por lojista (**C5**).

### 2. Design Visual e Clareza Analítica
* **Hierarquia Visual:** KPIs agregados posicionados no topo esquerdo (leitura em F/Z), seguidos pelos gráficos de tendência e detalhamento abaixo.
* **Semântica de Cores:** Azul (`#2F6DB5`) associado a receita e vendas efetivas; vermelho/terracota (`#B5452B`) reservado para devoluções e alertas de estouro de limite; formatação condicional aplicada nas matrizes de risco (**C2 / C4**).
* **Ajuste de Legibilidade:** Substituição/ajuste de escalas que comprimiam diferenças percentuais pequenas (como taxas de devolução entre 2% e 8%) e inclusão de rótulos de dados e linhas de referência (média/limite) para leitura imediata.

### 3. Interatividade e Governança de Filtros
* **Segmentações Sincronizadas:** Os filtros de `Mês` e `Canal` da **Visão Executiva** estão sincronizados com as Páginas 2 e 3 (`Canal` atua em segundo plano nas páginas internas para preservar área útil).
* **Edição de Interações Cruzadas:** Visuais de categoria e lojista configurados como **Filtrar** (funil) em vez de apenas *Realçar*; interações da matriz mensal bloqueadas (`Nenhum`) sobre gráficos de linha temporal para evitar colapso da série em um único ponto.
* **Navegação e Estado Inicial:** Inclusão de **Navegador de Páginas** no canto superior direito e botão **Limpar filtros** em todas as páginas principais. O arquivo `.pbix` foi salvo com todas as segmentações em **"Selecionar tudo"**, páginas auxiliares ocultas e o gráfico temporal no nível de **Mês**.

---

## 📁 Arquivos do Repositório

* `techshop_dashboard.pbix` — Arquivo principal do Microsoft Power BI Desktop.
* `README.md` — Visão geral, tabela de batimento (Etapa IV × Etapa V) e decisões técnicas.
* `modelo_powerbi.md` — Dicionário de dados, diagrama de relacionamentos e catálogo de medidas DAX.
* `docs/` — Documentação detalhada por página (`p1_visao_executiva.md`, `p2_produtos_canais.md`, `p3_devolucoes_limites.md`).