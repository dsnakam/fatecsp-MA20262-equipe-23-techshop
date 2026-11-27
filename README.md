# 📄 Página 1 — Visão Executiva (`p1_visao_executiva.md`)

## 🎯 Objetivo da Página
Oferecer uma visão consolidada do desempenho comercial do **TechShop** no **1º semestre de 2026**, permitindo acompanhar o faturamento total, as vendas líquidas, o volume de devoluções e a evolução mensal por lojista e região, além de servir como ponto de entrada para o detalhamento individual (*tooltip* e *drill-through*).

---

## 🧩 Estrutura de Visuais

| Código | Visual | Campos e Medidas | Objetivo Analítico |
| :--- | :--- | :--- | :--- |
| **V1** | **Cartão (KPIs)** | `[Faturamento]`, `[Vendas Líquidas]`, `[Valor Devolvido]`, `[Porcentagem Devolução]`, `[Qtd Cupons]` | Exibir os grandes números consolidados da operação no topo da página. |
| **V2** | **Gráfico de Linhas** | **Eixo X:** `dim_tempo` (Hierarquia: `Ano → Trimestre → Mês → Dia`)<br>**Eixo Y:** `[Faturamento]` | Mostrar a tendência temporal de receitas com suporte a *drill-down* (salvo no nível de **Mês**). |
| **V3** | **Gráfico de Barras** | **Eixo Y:** `dim_lojista[lojista]`<br>**Eixo X:** `[Faturamento]` (e formatação/dica com `[Porcentagem Devolução]`) | Comparar o desempenho entre lojistas e identificar quem puxa a receita ou apresenta risco de devolução (**C2**). |
| **V4** | **Mapa / Distribuição Regional** | **Localização / Eixo:** `dim_lojista[regiao]` (ou `cidade`)<br>**Tamanho / Valores:** `[Faturamento]` | Visualizar a concentração geográfica das vendas do TechShop. |
| **V5** | **Matriz (Mapa de Calor)** | **Linhas:** `dim_lojista[lojista]`<br>**Colunas:** `dim_tempo[nome_mes]`<br>**Valores:** `[Porcentagem Devolução]` (ou `[Faturamento]`) | Cruzar o desempenho mensal de cada lojista com formatação condicional de cor para destacar picos e desvios. |

---

## 🎛️ Filtros, Interações e Navegação

* **Segmentações de Dados:**
  * **`Mês` (`dim_tempo[nome_mes]`):** Seleção múltipla ativada, opção *"Selecionar tudo"* visível e **sincronizada** (visível) nas Páginas 1, 2 e 3.
  * **`Canal` (`fato_vendas[canal]`):** Seleção múltipla ativada, opção *"Selecionar tudo"* visível e **sincronizada** com as Páginas 2 e 3 (visível apenas na Página 1).
* **Interações Cruzadas (*Editar Interações*):**
  * Clicar em um lojista no **V3** **filtra** (funil) o **V1**, o **V2** e o **V5**, e **realça** o **V4**.
  * Clicar em uma célula do **V5** possui interação **Nenhuma** ($\oslash$) sobre o **V2**, evitando que a série mensal do gráfico de linhas seja reduzida a um único ponto.
* **Recursos Avançados:**
  * **Tooltip (`Dica Lojista`):** Vinculado ao **V3** e **V5**, exibindo `Faturamento`, `Valor Devolvido`, `Porcentagem Devolução` e `Qtd Cupons` ao passar o mouse.
  * **Drill-through (`Detalhe do Lojista`):** Acessível via *botão direito → Detalhamento* sobre qualquer lojista no **V3** ou **V5**.
  * **Navegação:** Menu superior direito com **Navegador de Páginas** e botão **Limpar filtros**.

---

## 📐 Medidas DAX Utilizadas na Página

```dax
Faturamento = SUM(fato_vendas[valor_total])

Vendas Líquidas = [Faturamento] - [Valor Devolvido]

Valor Devolvido = SUM(fato_devolucoes[valor_devolvido])

Porcentagem Devolução = DIVIDE([Valor Devolvido], [Faturamento], 0)

Qtd Cupons = DISTINCTCOUNT(fato_vendas[id_venda])