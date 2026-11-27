-- c1
SELECT
    p.cod_produto,
    p.nome AS produto,
    p.categoria,
    SUM(i.quantidade) AS qtd_itens,
    ROUND(
        SUM(i.quantidade * i.valor_unit - i.desconto), 2
    ) AS faturamento
FROM item_cupom i
JOIN produto p
    ON p.cod_produto = i.cod_produto
JOIN cupom c
    ON c.id_cupom = i.id_cupom
WHERE c.data_pedidos >= '2026-01-01'
  AND c.data_pedidos < '2026-07-01'
GROUP BY
    p.cod_produto,
    p.nome,
    p.categoria
ORDER BY faturamento DESC, p.cod_produto
LIMIT 10;


--c2
WITH resumo AS (
    SELECT
        Cod_Lojista,
        Mes_Inicio,
        SUM(CASE
            WHEN Status LIKE 'Conclu%'
            THEN CAST(Valor_Liquido AS REAL)
            ELSE 0
        END) AS faturamento,
        SUM(CASE
            WHEN Status LIKE 'Devolv%'
            THEN CAST(Valor_Liquido AS REAL)
            ELSE 0
        END) AS valor_devolvido
    FROM stg_pedidos
    GROUP BY Cod_Lojista, Mes_Inicio
)

SELECT
    l.cod_lojista,
    l.nome AS lojista,
    cal.ano_mes,
    ROUND(r.faturamento, 2) AS faturamento,
    ROUND(r.valor_devolvido, 2) AS valor_devolvido,
    ROUND(
        100.0 * r.valor_devolvido /
        NULLIF(r.faturamento, 0), 2
    ) AS pct_devolucao,
    ROUND(100.0 * m.limite_devolucao, 2)
        AS limite_devolucao,
    CASE
        WHEN 100.0 * r.valor_devolvido /
             NULLIF(r.faturamento, 0) >
             100.0 * m.limite_devolucao
        THEN 'Acima do limite'
        ELSE 'Dentro do limite'
    END AS situacao
FROM resumo r
JOIN lojista l
    ON l.cod_lojista = r.Cod_Lojista
JOIN calendario cal
    ON cal.data = date(
        substr(r.Mes_Inicio, 7, 4) || '-' ||
        substr(r.Mes_Inicio, 4, 2) || '-' ||
        substr(r.Mes_Inicio, 1, 2)
    )
JOIN meta_mensal m
    ON m.cod_lojista = r.Cod_Lojista
    AND m.ano_mes = cal.ano_mes
ORDER BY l.cod_lojista, cal.ano_mes;

--c3

SELECT
    l.nome AS lojista,
    c.canal,
    COUNT(DISTINCT c.id_cupom) AS qtd_cupons,
    ROUND(
        SUM(i.quantidade * i.valor_unit - i.desconto), 2
    ) AS faturamento,
    ROUND(
        SUM(i.quantidade * i.valor_unit - i.desconto)
        / COUNT(DISTINCT c.id_cupom), 2
    ) AS ticket_medio
FROM item_cupom i
JOIN cupom c
    ON c.id_cupom = i.id_cupom
JOIN lojista l
    ON l.cod_lojista = c.cod_lojista
GROUP BY l.nome, c.canal
ORDER BY l.nome, c.canal;

-- C4) Lojistas e meses acima do limite de devolução
-- Considera também meses sem pedidos na base de comparação

WITH resumo AS (
    SELECT
        Cod_Lojista,
        Mes_Inicio,
        SUM(CASE
            WHEN Status LIKE 'Conclu%'
            THEN CAST(Valor_Liquido AS REAL)
            ELSE 0
        END) AS faturamento,
        SUM(CASE
            WHEN Status LIKE 'Devolv%'
            THEN CAST(Valor_Liquido AS REAL)
            ELSE 0
        END) AS valor_devolvido
    FROM stg_pedidos
    GROUP BY Cod_Lojista, Mes_Inicio
)

SELECT
    m.cod_lojista,
    m.ano_mes,
    ROUND(COALESCE(r.faturamento, 0), 2) AS faturamento,
    ROUND(COALESCE(r.valor_devolvido, 0), 2)
        AS valor_devolvido,
    ROUND(
        100.0 * COALESCE(r.valor_devolvido, 0)
        / NULLIF(r.faturamento, 0), 2
    ) AS pct_devolucao,
    ROUND(100.0 * m.limite_devolucao, 2)
        AS limite_devolucao
FROM meta_mensal m
LEFT JOIN resumo r
    ON r.Cod_Lojista = m.cod_lojista
    AND date(
        substr(r.Mes_Inicio, 7, 4) || '-' ||
        substr(r.Mes_Inicio, 4, 2) || '-' ||
        substr(r.Mes_Inicio, 1, 2)
    ) = m.ano_mes || '-01'
WHERE
    100.0 * COALESCE(r.valor_devolvido, 0)
    / NULLIF(r.faturamento, 0)
    > 100.0 * m.limite_devolucao
ORDER BY m.cod_lojista, m.ano_mes;


-- C5) Principal canal de faturamento de cada lojista
EXPLAIN QUERY PLAN
WITH faturamento_canal AS (
    SELECT
        c.cod_lojista,
        c.canal,
        SUM(i.quantidade * i.valor_unit - i.desconto)
            AS faturamento
    FROM cupom c
    JOIN item_cupom i
        ON i.id_cupom = c.id_cupom
    GROUP BY c.cod_lojista, c.canal
),

resumo AS (
    SELECT
        cod_lojista,
        canal,
        faturamento,
        SUM(faturamento) OVER (
            PARTITION BY cod_lojista
        ) AS faturamento_total
    FROM faturamento_canal
),

ranking AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY cod_lojista
            ORDER BY faturamento DESC
        ) AS posicao
    FROM resumo
)

SELECT
    l.cod_lojista,
    l.nome AS lojista,
    r.canal AS principal_canal,
    ROUND(r.faturamento, 2) AS faturamento_canal,
    ROUND(r.faturamento_total, 2) AS faturamento_total,
    ROUND(
        100.0 * r.faturamento /
        NULLIF(r.faturamento_total, 0), 2
    ) AS pct_participacao
FROM ranking r
JOIN lojista l
    ON l.cod_lojista = r.cod_lojista
WHERE r.posicao = 1
ORDER BY l.cod_lojista;