# 📊 Dashboard TechShop — Power BI

![Power BI](https://img.shields.io/badge/Power%20BI-Desktop-F2C811?logo=powerbi&logoColor=black)
![DAX](https://img.shields.io/badge/DAX-Medidas-0078D4)
![Fonte](https://img.shields.io/badge/Fonte-SQLite%20via%20ODBC-003B57?logo=sqlite&logoColor=white)
![Modelo](https://img.shields.io/badge/Modelo-Star%20Schema-5C2D91)

Etapa final do projeto da disciplina **Microinformática Aplicada (ILP590)**, do curso de **Análise e Desenvolvimento de Sistemas** da **FATEC São Paulo** (2º semestre de 2026).

O dashboard consolida vendas, mix de produtos, desempenho por canal e **governança de devoluções** da TechShop no **1º semestre de 2026**, respondendo às perguntas de negócio **C1 a C5**. Os dados vêm das *views* do banco SQLite da [etapa 5](../05-sql), importadas via ODBC.

> ⚠️ A TechShop, seus lojistas e todos os dados são **fictícios**, criados para fins didáticos.

📄 Versão em PDF: [`Techshop_Dashboard.pdf`](Techshop_Dashboard.pdf) · 📦 Arquivo do relatório: [`Techshop_Dashboard.pbix`](Techshop_Dashboard.pbix)

---

## 🖼️ Prévia

![Visão Executiva](evidencias/p1_visao.png)
*Visão Executiva (captura com o filtro de canal em "Aplicativo").*

![Produtos e Canais](evidencias/p2_produtos.png)
*Produtos & Canais.*

![Devoluções e Limites](evidencias/p3_devolucoes.png)
*Devoluções & Limites (captura com o lojista TechNova Oficial selecionado).*

![Detalhe do Lojista](evidencias/detalhe_lojista.png)
*Detalhe do Lojista (página de drill-through).*

---

## 🗂️ Páginas

| Página | Tipo | Objetivo | Consultas |
|---|---|---|:--:|
| **Visão Executiva** | Principal | Faturamento, ticket médio, cupons, margem e % de devolução; evolução mês a mês; desempenho por canal; lojistas e meses acima do limite. | C2, C3, C4 |
| **Produtos & Canais** | Principal | Top 10 produtos, margem × faturamento por produto, peso de cada categoria e faturamento por lojista e canal. | C1, C5 |
| **Devoluções & Limites** | Principal | Vendas líquidas vs. valor devolvido, evolução da taxa de devolução e auditoria do limite contratual por lojista. | C2, C4 |
| **Detalhe do Lojista** | *Drill-through* | KPIs, ticket médio por canal e distribuição do faturamento por turno. | C3 |
| **Conferência** | Auditoria | Medidas de controle do modelo: diferença de faturamento, contagem de linhas e vendas sem data, lojista ou produto. | — |
| **Dica Lojista** | *Tooltip* 320×240 (oculta) | Mini painel ao passar o mouse sobre um lojista: faturamento, valor devolvido, % devolução e cupons. | — |

**Segmentações por página:** Canal e Mês (Visão Executiva), Categoria e Mês (Produtos & Canais), Lojista e Mês (Devoluções & Limites).

---

## 🧱 Modelo de dados

Esquema estrela com relacionamentos `1:*` de filtro único, das dimensões para as tabelas fato. As medidas ficam na tabela `_Medidas`.

```mermaid
erDiagram
    dim_lojista ||--o{ fato_vendas : cod_lojista
    dim_produto ||--o{ fato_vendas : cod_produto
    dim_tempo   ||--o{ fato_vendas : data
    dim_lojista ||--o{ fato_metas  : cod_lojista
    dim_tempo   ||--o{ fato_metas  : periodo
```

| Tabela | Grão | Origem (view SQLite) |
|---|---|---|
| `fato_vendas` | Um item de pedido | `fato_vendas` |
| `fato_metas` | Um lojista em um mês (limites de cancelamento e devolução) | `fato_metas` |
| `dim_lojista`, `dim_produto`, `dim_tempo` | Dimensões | `dim_lojista`, `dim_produto`, `dim_tempo` |

Não existe tabela de devoluções: elas são identificadas pelo `status` em `fato_vendas`. Diagrama original do Power BI: [`docs/diagrama_modelo.png`](docs/diagrama_modelo.png).

---

## 🧮 Medidas DAX

| Medida | Definição |
|---|---|
| `Faturamento` | `SUMX(fato_vendas, quantidade * valor_unit - desconto)`, somando **todos os status** |
| `Faturamento Bruto` | `SUMX(fato_vendas, quantidade * valor_unit)` |
| `Faturamento Válido` | Soma de `valor_liquido` excluindo pedidos `Cancelado` e `Devolvido` |
| `Faturamento 1S 2026` / `Qtd Itens 1S 2026` | Os mesmos indicadores filtrados em 2026, meses 1 a 6 |
| `Qtd Cupons` | `DISTINCTCOUNT(fato_vendas[id_cupom])` |
| `Qtd Itens` | `SUM(fato_vendas[quantidade])` |
| `Ticket Médio` | `DIVIDE([Faturamento], [Qtd Cupons])` |
| `Itens por Cupom` | `DIVIDE([Qtd Itens], [Qtd Cupons])` |
| `Vendas Líquidas` | `[Faturamento] - [Valor Devolvido]` |
| `Valor Devolvido` | Valor líquido dos pedidos com status `Devolvido` |
| `Porcentagem Devolução` | `Valor Devolvido` ÷ faturamento dos pedidos **concluídos** (mesma regra das consultas C2 e C4) |
| `Limite Devolução` e `Status Limite Devolução` | Limite contratual do lojista (de `fato_metas`) e situação "Acima do Limite" / "Dentro do Limite" |
| `Lucro Bruto` e `Margem Bruta %` | Valor líquido menos custo, e esse lucro sobre o valor líquido |

Código das medidas: [`dax/medidas_finais.dax`](dax/medidas_finais.dax). Consultas Power Query (M) de cada tabela: [`m/`](m).

---

## ✅ Batimento SQL × Power BI

Conferência entre o banco `techshop.db` (consultas e CSVs da [etapa 5](../05-sql/evidencias)) e os visuais do relatório, com as segmentações em *"Selecionar tudo"*.

| Item | SQL | Power BI | Status |
|---|---|---|:--:|
| Cupons, faturamento bruto, faturamento e custo | 474 · R$ 173.876,07 · R$ 168.696,68 · R$ 108.832,00 | Mesmos valores na página Conferência (diferença = R$ 0) | ✅ |
| Valor devolvido e % de devolução da rede | R$ 24.463,90 · 20,78% | R$ 24,4639 mil · 20,78% (Detalhe do Lojista) | ✅ |
| Lucro bruto e margem | R$ 59.864,68 · 35,5% | R$ 59,86 mil · 0,35 (Produtos & Canais) | ✅ |
| **C1** Top 10 produtos | `c1_ranking.csv`: Tablet 10 Polegadas R$ 30.629,27 (26 itens) | Mesmos 10 produtos e valores (em R$ mil) no gráfico Top 10 | ✅ |
| **C2 / C4** % de devolução × limite | `c2_meta.csv` e `c4_devolucao.csv` | TechNova Oficial: 21,95% (R$ 8.806,60 ÷ R$ 40.114,07), limite médio de 10% | ✅ no total do lojista · ⏳ meses e demais lojistas a conferir |
| **C3** Cupons, faturamento e ticket por canal | `c3_ticket.csv`: Aplicativo soma 158 cupons, R$ 52.439,83 e ticket R$ 331,90 | Mesmos valores (matriz por canal) | ✅ |
| **C5** Canal principal por lojista | `c5_filial.csv`: TechNova → Aplicativo (38,13%), ByteMax → Site (34,41%), Conecta → Site (44,67%) | Faturamento e cupons por canal conferem; o visual exibe `% do total geral` (ex.: ByteMax/Site 11,54%), não a participação dentro do lojista | ⚠️ ajustar o visual |

> 💡 O `Faturamento` do dashboard soma todos os status, mas o `% de devolução` usa só os pedidos concluídos no denominador, como no SQL. Por isso o % exibido é maior que `Valor Devolvido ÷ Faturamento` (21,95% contra 15,15% para a TechNova).

---

## 🧠 Decisões de projeto

- **Hierarquia visual:** KPIs no topo à esquerda, seguidos de tendência e detalhamento.
- **Cores:** azul `#2F6DB5` para receita e vendas efetivas; vermelho `#B20000` reservado para devoluções e estouro de limite, com formatação condicional nas matrizes de risco (C2 / C4). O tema está em [`tema/tema_techshop.json`](tema/tema_techshop.json).
- **Divisões seguras:** uso de `DIVIDE(..., ..., 0)` e de `REMOVEFILTERS()` nos cálculos de participação.
- **Segmentações sincronizadas:** o filtro de `Mês` acompanha o usuário entre as páginas, e `Canal` atua em segundo plano nas páginas internas para preservar área útil.
- **Interações cruzadas:** visuais de categoria e lojista usam *Filtrar* em vez de *Realçar*; a matriz mensal não filtra o gráfico de linhas, para manter a série completa.
- **Navegação e estado inicial:** navegador de páginas e botão **Limpar todas as segmentações** nas páginas principais. O arquivo é salvo com as segmentações em *"Selecionar tudo"*, páginas auxiliares ocultas e o gráfico temporal no nível de mês.

---

## 📁 Arquivos desta pasta

```text
06-powerbi-dashboard/
├── README.md
├── Techshop_Dashboard.pbix     # Relatório (modo Import)
├── Techshop_Dashboard.pdf      # Exportação do relatório
├── dax/
│   ├── medidas_finais.dax      # Medidas DAX
│   └── validacao.dax           # Consultas de validação (em branco)
├── m/                          # Power Query: dim_lojista, dim_produto, dim_tempo, fato_metas, fato_vendas
├── tema/tema_techshop.json     # Tema de cores
├── docs/diagrama_modelo.png    # Diagrama do modelo
└── evidencias/                 # Capturas das páginas e da conferência
```

---

## ▶️ Como abrir e atualizar

1. Abra `Techshop_Dashboard.pbix` no **Power BI Desktop** (Windows). Os dados já estão importados, então o relatório abre sem conexão.
2. Para **atualizar** os dados, instale o *SQLite3 ODBC Driver* e crie um DSN apontando para [`../05-sql/techshop.db`](../05-sql/techshop.db).
3. No Power BI, ajuste o parâmetro `pConexaoODBC` para o nome do seu DSN e clique em **Atualizar**.
4. Use **Limpar todas as segmentações** para voltar ao estado inicial e clique com o botão direito em um lojista para abrir o **Detalhe do Lojista**.
