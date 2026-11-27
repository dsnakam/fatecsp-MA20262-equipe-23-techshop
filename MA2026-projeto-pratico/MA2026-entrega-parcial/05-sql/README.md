# TechShop — Banco de Dados e Análise de Vendas

## 1. Sobre o projeto

O **TechShop** é um projeto de banco de dados desenvolvido com SQLite, com o objetivo de organizar dados de vendas de uma rede varejista e permitir análises sobre faturamento, produtos, lojistas, devoluções e desempenho comercial.

O projeto contempla a preparação e transformação dos dados, a modelagem relacional, a criação de views analíticas e a integração com o Power BI.

## 2. Tecnologias utilizadas

- **SQLite:** criação e gerenciamento do banco de dados.
- **DB Browser for SQLite:** administração do banco e execução de consultas SQL.
- **SQL:** tratamento, transformação, consultas e criação de views.
- **Power BI:** modelagem analítica e construção de relatórios.
- **ODBC:** conexão entre o banco SQLite e o Power BI.

## 3. Estrutura do banco de dados

O banco está organizado em tabelas de staging, tabelas operacionais e views analíticas.

### 3.1. Tabelas de staging

As tabelas de staging recebem os dados de origem antes de sua transformação e inserção nas tabelas definitivas.

| Tabela | Descrição |
|---|---|
| `stg_pedidos` | Dados originais dos pedidos e seus itens |
| `stg_produto` | Cadastro original de produtos |
| `stg_lojista` | Cadastro original de lojistas |
| `stg_metas` | Limites mensais de cancelamento e devolução |

### 3.2. Tabelas operacionais

| Tabela | Descrição |
|---|---|
| `cupom` | Informações dos pedidos, lojistas, datas, pagamentos, canais e status |
| `item_cupom` | Produtos, quantidades, valores e descontos de cada pedido |
| `produto` | Cadastro de produtos, categorias, preços e custos |
| `lojista` | Cadastro dos lojistas |
| `meta_mensal` | Limites mensais de cancelamento e devolução por lojista |
| `calendario` | Dimensão temporal com informações de datas, meses, trimestres e feriados |
| `clima_diario` | Informações climáticas diárias |

## 4. Views analíticas

Foram criadas cinco views para organizar os dados e facilitar sua utilização nas análises.

| View | Finalidade |
|---|---|
| `dim_lojista` | Dimensão de lojistas |
| `dim_produto` | Dimensão de produtos |
| `dim_tempo` | Dimensão temporal |
| `fato_vendas` | Dados de vendas em nível de item do pedido |
| `fato_metas` | Metas e limites mensais dos lojistas |

A view `fato_vendas` reúne informações dos pedidos e seus respectivos itens, incluindo quantidade, valor bruto, valor líquido, custo total, pagamento, canal, status e turno da venda.

A view `fato_metas` organiza os limites mensais de cancelamento e devolução por lojista.

## 5. Consultas analíticas

Foram desenvolvidas consultas SQL para responder a questões relacionadas ao desempenho comercial da TechShop.

- **C1 — Produtos mais vendidos:** identificação dos produtos com maior quantidade vendida e faturamento no primeiro semestre de 2026.
- **C2 — Devoluções por lojista e mês:** comparação dos percentuais de devolução com os limites estabelecidos para cada lojista.
- **C3 — Desempenho por canal:** análise do faturamento e do ticket médio por lojista e canal de venda.
- **C4 — Limites de devolução:** identificação dos lojistas e períodos que ultrapassaram os limites estabelecidos.
- **C5 — Análise de desempenho:** indicadores e comparações comerciais adaptados à estrutura e às informações disponíveis no banco TechShop.

As consultas consideram os status dos pedidos para distinguir vendas concluídas, cancelamentos e devoluções, conforme o objetivo de cada análise.

## 6. Conferência e validação dos dados

Foram executadas cinco etapas de conferência para verificar a consistência dos dados e dos resultados.

### K1 — Batimento de dados

Comparação entre os registros das tabelas de staging e as tabelas definitivas.

Foram conferidos:
- Quantidade de registros e identificadores de pedidos.
- Quantidade total de itens.
- Valores financeiros.
- Quantidade de produtos, lojistas e metas.

Após os ajustes de carga e conversão dos valores monetários, os dados foram reconciliados.

### K2 — Integridade referencial

Execução de verificações de integridade referencial por meio do comando `PRAGMA foreign_key_check`.

### K3 — Verificação de registros órfãos

Verificação de referências inexistentes entre as tabelas, incluindo:
- Itens sem cupom.
- Itens sem produto.
- Cupons sem lojista.
- Cupons fora do calendário.
- Cupons sem itens.
- Metas sem lojista.

Os testes retornaram zero ocorrências.

### K4 — Indicadores por lojista

Conferência do faturamento bruto, faturamento líquido, quantidade de cupons e custo total por lojista.

| Indicador | Resultado da rede |
|---|---:|
| Faturamento bruto | R$ 121.218,40 |
| Faturamento líquido | R$ 117.717,04 |
| Cupons concluídos | 337 |
| Custo total | R$ 76.022,50 |

Os indicadores consideram somente pedidos com status concluído.

### K5 — Indicadores gerais da rede

Cálculo dos principais indicadores de desempenho:

| Indicador | Resultado |
|---|---:|
| Ticket médio | R$ 349,31 |
| Itens por cupom | 1,34 |
| Margem bruta | 35,4% |

O indicador original relacionado à participação de bebidas frias não foi utilizado, pois as categorias existentes no cadastro de produtos da TechShop não contemplam esse tipo de classificação.

## 7. Integração com Power BI

### 7.1. Conexão com o banco de dados

A integração da TechShop com o Power BI será realizada por meio do conector ODBC, utilizando o driver gratuito **SQLite3 ODBC Driver**.

O banco de dados SQLite será disponibilizado por meio de uma fonte de dados (DSN) configurada para apontar para o arquivo do banco da TechShop.

**Modo de conexão:** Importar (Import).

Nesse modo, os dados são copiados para o arquivo `.pbix`, permitindo a utilização dos relatórios sem a necessidade de manter uma conexão ativa com o banco SQLite.

### 7.2. Views utilizadas

O Power BI importará exclusivamente as cinco views analíticas:

- `dim_lojista`
- `dim_produto`
- `dim_tempo`
- `fato_vendas`
- `fato_metas`

As tabelas de staging (`stg_`) e as tabelas operacionais não serão importadas individualmente.

### 7.3. Relacionamentos

Os relacionamentos serão configurados manualmente no modelo do Power BI:

| Tabela de origem | Coluna | Tabela de destino | Coluna |
|---|---|---|---|
| `fato_vendas` | `cod_lojista` | `dim_lojista` | `cod_lojista` |
| `fato_vendas` | `cod_produto` | `dim_produto` | `cod_produto` |
| `fato_vendas` | `data` | `dim_tempo` | `data` |
| `fato_metas` | `cod_lojista` | `dim_lojista` | `cod_lojista` |

Os relacionamentos serão configurados com cardinalidade muitos para um (N:1) e direção de filtro única, das dimensões para as tabelas fato.

**Observação sobre a dimensão temporal:** a `dim_tempo` possui granularidade diária, enquanto `fato_metas` possui granularidade mensal. Por esse motivo, não será criado um relacionamento direto entre `fato_metas[mes_inicio]` e `dim_tempo[mes_inicio]`, pois essa coluna se repete na dimensão diária.

Caso seja necessário analisar as metas por período, poderá ser criada uma dimensão mensal com valores únicos de `ano_mes`, permitindo o relacionamento adequado com `fato_metas`.

### 7.4. Tratamento dos dados

Durante a importação, os tipos de dados serão conferidos no Power Query:

- Datas serão convertidas para o tipo Data.
- Horários serão convertidos para o tipo Hora.
- Valores numéricos serão conferidos para garantir que sejam reconhecidos como números e não como textos.
- Colunas de identificação serão mantidas com tipos compatíveis com seus respectivos códigos.

### 7.5. Medidas

As medidas e indicadores serão implementados no Power BI utilizando DAX, com base nas views analíticas da TechShop.

Entre os indicadores previstos estão:

- Faturamento bruto e líquido.
- Quantidade de cupons.
- Ticket médio.
- Quantidade de itens vendidos.
- Custo total.
- Margem bruta.
- Percentuais de cancelamento e devolução em relação aos limites estabelecidos.

## 8. Considerações finais

O projeto TechShop contempla a estruturação de um banco de dados relacional, o tratamento e a validação dos dados, a criação de consultas analíticas e a preparação de uma camada de dados para utilização no Power BI.

A separação entre tabelas de staging, tabelas operacionais e views analíticas permite organizar o processo de transformação e facilitar a análise das informações comerciais da rede.