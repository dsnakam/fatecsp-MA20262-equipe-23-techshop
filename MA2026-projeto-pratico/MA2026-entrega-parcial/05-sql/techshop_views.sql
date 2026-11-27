
-- =============================================================
-- techshop_views.sql
-- Camada analítica em estrela - TechShop
-- Views para importação no Power BI
-- =============================================================

-- 1. Remover views anteriores, se existirem
DROP VIEW IF EXISTS fato_metas;
DROP VIEW IF EXISTS fato_vendas;
DROP VIEW IF EXISTS dim_tempo;
DROP VIEW IF EXISTS dim_produto;
DROP VIEW IF EXISTS dim_lojista;


-- =============================================================
-- 2. DIMENSÕES
-- =============================================================

-- Dimensão lojista
CREATE VIEW dim_lojista AS
SELECT
    cod_lojista,
    nome AS lojista,
    cidade,
    razao_social
FROM lojista;


-- Dimensão produto
CREATE VIEW dim_produto AS
SELECT
    cod_produto,
    nome AS produto,
    categoria,
    preco_ref,
    custo
FROM produto;


-- Dimensão tempo
CREATE VIEW dim_tempo AS
SELECT
    data,
    ano,
    mes,
    nome_mes,
    ano_mes,
    mes_inicio,
    trimestre,
    dia_semana,
    nome_dia,
    fim_de_semana,
    feriado
FROM calendario;


-- =============================================================
-- 3. TABELA FATO DE VENDAS
-- Grão: um item de um cupom
-- =============================================================

CREATE VIEW fato_vendas AS
SELECT
    i.id_cupom,
    c.data_pedidos AS data,
    c.hora_pedidos AS hora,
    c.cod_lojista,
    i.cod_produto,
    i.quantidade,
    i.valor_unit,
    i.desconto,

    i.quantidade * i.valor_unit AS valor_bruto,

    i.quantidade * i.valor_unit - i.desconto AS valor_liquido,

    i.quantidade * p.custo AS custo_total,

    c.pagamento,
    c.canal,

    CASE
        WHEN c.hora_pedidos < '12:00:00' THEN 'Manhã'
        WHEN c.hora_pedidos < '18:00:00' THEN 'Tarde'
        ELSE 'Noite'
    END AS turno

FROM item_cupom i
JOIN cupom c
    ON c.id_cupom = i.id_cupom
JOIN produto p
    ON p.cod_produto = i.cod_produto;


-- =============================================================
-- 4. TABELA FATO DE METAS
-- Grão: um lojista em um mês
-- =============================================================

CREATE VIEW fato_metas AS
SELECT
    cod_lojista,
    ano_mes,
    ano_mes || '-01' AS mes_inicio,
    limite_cancelamento,
    limite_devolucao
FROM meta_mensal;
