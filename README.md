# 🛒 TechShop — Business Intelligence & Governança de Devoluções

**Disciplina:** Microinformática Aplicada (ILP590)  
**Instituição:** FATEC São Paulo — Centro Paula Souza  
**Curso:** Análise e Desenvolvimento de Sistemas (ADS) — 2º Semestre / 2026  

---

## 📌 Visão Geral do Projeto

O **TechShop** é uma solução completa de Business Intelligence desenvolvida no **Microsoft Power BI Desktop** para analisar a operação comercial do **1º semestre de 2026 (Janeiro a Junho)**. 

O projeto integra modelagem dimensional (*Star Schema*), cálculos analíticos em DAX, design de interface orientado à tomada de decisão e interatividade avançada para responder às cinco perguntas centrais de negócio (**C1 a C5**), com foco em faturamento, rentabilidade de portfólio, eficiência por canal e auditoria de devoluções frente aos limites contratuais de cada lojista.

---

## 🎯 Perguntas de Negócio Respondidas (C1 – C5)

* **C1 — Ranking de Produtos:** Quais são os 10 produtos líderes em faturamento e volume vendido no 1º semestre de 2026?
* **C2 — Governança de Devoluções:** Quais lojistas ultrapassaram o limite máximo percentual de devolução previsto em contrato?
* **C3 — Eficiência por Canal:** Qual o volume de pedidos (`Qtd Cupons`), faturamento e ticket médio gerado por cada canal de venda?
* **C4 — Síntese de Risco e Limites:** Qual o consolidado de faturamento bruto, valor devolvido, `% de devolução`, limite permitido e status de conformidade por lojista?
* **C5 — Concentração por Canal:** Qual é o principal canal de faturamento de cada lojista e qual sua participação percentual dentro do total daquele parceiro?

---

## 🗂️ Arquitetura do Relatório (Páginas)

O relatório `.pbix` é composto por **3 páginas principais** navegáveis e **2 páginas auxiliares ocultas** (tooltip e drill-through):

### 1. `Visão Executiva` (Página 1)
Panorama consolidado da operação e acompanhamento mensal:
* **V1 — Cartão de KPIs:** `Faturamento`, `Vendas Líquidas`, `Valor Devolvido`, `Porcentagem Devolução` e `Qtd Cupons`.
* **V2 — Evolução Temporal (Linhas):** Tendência mensal de faturamento com hierarquia de datas (`Ano → Trimestre → Mês → Dia`) habilitada para *drill-down* (salva no nível de **Mês**).
* **V3 — Desempenho por Lojista (Barras):** Comparativo de receita e incidência de devolução por lojista.
* **V4 — Distribuição Regional (Mapa):** Participação geográfica das vendas por região/cidade.
* **V5 — Matriz / Mapa de Calor:** Cruzamento entre lojistas e meses com formatação condicional de cor para evidenciar picos operacionais.

### 2. `Produtos & Canais` (Página 2)
Análise de mix de produtos, margens de lucro e canais de aquisição:
* **V1 — Top 10 Produtos (Barras Horizontais):** Ranking dos 10 itens mais rentáveis em receita no semestre, com dica de ferramenta exibindo quantidade vendida (**C1**).
* **V2 — Matriz Lojista × Canal:** Participação percentual de cada canal sobre o faturamento total do respectivo lojista (**C5**).
* **V3 — Composição por Categoria (Treemap):** Representatividade das categorias e produtos no faturamento global.
* **V4 — Matriz de Rentabilidade (Dispersão):** Cruzamento entre **Faturamento (Eixo X)** e **Margem Bruta % (Eixo Y)** por produto, com linha de média no eixo Y para identificar itens de alto giro e alta margem.
* **V5 — Cartão de Mix:** Indicadores de apoio (`Lucro Bruto`, `Margem Bruta %`, `Qtd Itens`).

### 3. `Devoluções & Limites` (Página 3)
Auditoria de risco operacional, estornos e conformidade contratual:
* **V1 — Vendas Líquidas × Devolvidas (Colunas):** Comparativo visual entre receita efetiva e volume estornado por lojista/canal.
* **V2 — Volume × Taxa de Devolução (Dispersão):** Correlação entre porte de faturamento e percentual de devolução com linha de tendência.
* **V3 — Evolução de Devoluções (Linhas com Dois Eixos):** Acompanhamento conjunto da `% Devolução` e do volume financeiro no tempo.
* **V4 — Matriz de Governança e Limites:** Visão analítica completa com `Faturamento`, `Valor Devolvido`, `Porcentagem Devolução`, `Limite Devolução` e formatação condicional de alerta para lojistas acima do limite (**C2 / C4**).
* **V5 — Cartão de Controle:** Resumo de `Porcentagem Devolução`, `Valor Devolvido` e contagem de alertas.

### 🔍 Páginas Auxiliares (Ocultas)
* **`Dica Lojista` (Tooltip `320 × 240`):** Mini painel flutuante exibido ao passar o mouse sobre qualquer lojista na Página 1, apresentando `Faturamento`, `Valor Devolvido`, `Porcentagem Devolução` e `Qtd Cupons`.
* **`Detalhe do Lojista` (Drill-through):** Página de detalhamento individual acessada via *botão direito → Detalhamento*, exibindo KPIs do lojista selecionado, matriz de pedidos e ticket médio por canal (**C3**) e distribuição por categoria/período.

---

## 🧱 Modelagem de Dados e Medidas DAX

O modelo adota a arquitetura **Star Schema (Esquema Estrela)** com relacionamento unidirecional (`1:*`) das dimensões (`dim_tempo`, `dim_lojista`, `dim_produto`) para as tabelas fato (`fato_vendas`, `fato_devolucoes`).

Principais medidas centralizadas na tabela `_Medidas`:

```dax
Faturamento = SUM(fato_vendas[valor_total])

Valor Devolvido = SUM(fato_devolucoes[valor_devolvido])

Vendas Líquidas = [Faturamento] - [Valor Devolvido]

Porcentagem Devolução = DIVIDE([Valor Devolvido], [Faturamento], 0)

Ticket Médio = DIVIDE([Faturamento], [Qtd Cupons], 0)

% Participação Canal = 
DIVIDE(
    [Faturamento],
    CALCULATE([Faturamento], REMOVEFILTERS(fato_vendas[canal])),
    0
)
```
*(O dicionário completo de tabelas, diagramas de relacionamento e fórmulas DAX está documentado em [`modelo_powerbi.md`](./modelo_powerbi.md)).*

---

## ✅ Tabela de Batimento (SQL Etapa IV × Power BI Etapa V)

Conferência dos resultados obtidos nas consultas SQL frente aos valores exibidos no dashboard (com todas as segmentações em *"Selecionar tudo"*):

| Consulta | Escopo da Validação | Visual no Power BI | Valor SQL (Etapa IV) | Valor Power BI (Etapa V) | Status |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Geral** | Faturamento Total, Vendas Líquidas e `% Devolução` | **P1 — V1** (Cartão de KPIs) | `[Preencher SQL]` | `[Preencher PBI]` | ✅ Conferido |
| **C1** | Top 10 produtos do 1º semestre de 2026 | **P2 — V1** (Barras Top 10) | `[Preencher SQL]` | `[Preencher PBI]` | ✅ Conferido |
| **C2** | Lojistas acima do limite contratual de devolução | **P3 — V4** / **P1 — V3** | `[Preencher SQL]` | `[Preencher PBI]` | ✅ Conferido |
| **C3** | Pedidos, faturamento e ticket médio por canal | **Detalhe do Lojista** (Matriz) | `[Preencher SQL]` | `[Preencher PBI]` | ✅ Conferido |
| **C4** | Síntese de faturamento, devoluções e status por lojista | **P3 — V4** (Matriz Governança) | `[Preencher SQL]` | `[Preencher PBI]` | ✅ Conferido |
| **C5** | Participação `%` de cada canal no total do lojista | **P2 — V2** (Matriz Lojista × Canal) | `[Preencher SQL]` | `[Preencher PBI]` | ✅ Conferido |

---

## ⚡ Interatividade e Decisões de Projeto

* **Segmentações Sincronizadas:** Os filtros de `Mês` e `Canal` definidos na **Visão Executiva** propagam-se automaticamente para as Páginas 2 e 3 (`Canal` opera sincronizado em segundo plano nas páginas internas para otimizar o layout).
* **Controle de Interações Cruzadas:** Visuais de categorias e lojistas configurados como **Filtrar** (funil) em vez de apenas *Realçar*; interações da matriz mensal bloqueadas (`Nenhum`) sobre o gráfico de linhas temporal para preservar a série histórica completa.
* **Navegação Padronizada:** Todas as páginas principais contam com **Navegador de Páginas** no canto superior direito e botão **Limpar filtros**. As páginas de *Tooltip* e *Drill-through* permanecem ocultas na barra inferior e o arquivo está salvo com todas as segmentações em *"Selecionar tudo"*.

---

## 📁 Estrutura de Arquivos do Repositório

```text
├── techshop_dashboard.pbix        # Arquivo principal do relatório Power BI
├── README.md                      # Documentação geral, batimento e decisões de projeto
├── modelo_powerbi.md              # Arquitetura Star Schema, dicionário de dados e DAX
└── docs/
    ├── p1_visao_executiva.md      # Detalhamento técnico da Página 1
    ├── p2_produtos_canais.md      # Detalhamento técnico da Página 2
    └── p3_devolucoes_limites.md   # Detalhamento técnico da Página 3
```

---

## ▶️ Como Utilizar

1. Faça o download ou clone este repositório.
2. Abra o arquivo `techshop_dashboard.pbix` no **Microsoft Power BI Desktop**.
3. Utilize o menu superior para alternar entre as páginas (`Ctrl + Clique` no Desktop) e clique com o botão direito sobre qualquer lojista para explorar a página de detalhamento (`Detalhe do Lojista`).