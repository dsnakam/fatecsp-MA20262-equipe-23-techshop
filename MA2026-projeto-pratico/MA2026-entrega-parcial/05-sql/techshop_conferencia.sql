--k1
SELECT
    COUNT(*) AS total,
    SUM(quantidade) AS quantidade_total,
    ROUND(SUM(quantidade * valor_unit - desconto), 2) AS faturamento
FROM item_cupom;

--k2
PRAGMA foreign_key_check;

--k3
SELECT 'Itens sem cupom' AS teste, COUNT(*) AS ocorrencias
FROM item_cupom i
LEFT JOIN cupom c ON c.id_cupom = i.id_cupom
WHERE c.id_cupom IS NULL

UNION ALL

SELECT 'Itens sem produto', COUNT(*)
FROM item_cupom i
LEFT JOIN produto p ON p.cod_produto = i.cod_produto
WHERE p.cod_produto IS NULL

UNION ALL

SELECT 'Cupons sem lojista', COUNT(*)
FROM cupom c
LEFT JOIN lojista l ON l.cod_lojista = c.cod_lojista
WHERE l.cod_lojista IS NULL

UNION ALL

SELECT 'Cupons fora do calendario', COUNT(*)
FROM cupom c
LEFT JOIN calendario cal ON cal.data = c.data_pedidos
WHERE cal.data IS NULL

UNION ALL

SELECT 'Cupons sem item', COUNT(*)
FROM cupom c
LEFT JOIN item_cupom i ON i.id_cupom = c.id_cupom
WHERE i.id_cupom IS NULL

UNION ALL

SELECT 'Metas sem lojista', COUNT(*)
FROM meta_mensal m
LEFT JOIN lojista l ON l.cod_lojista = m.cod_lojista
WHERE l.cod_lojista IS NULL;

--k4
SELECT
    v.cod_lojista,
    ROUND(SUM(v.valor_bruto), 2) AS fat_bruto,
    ROUND(SUM(v.valor_liquido), 2) AS faturamento,
    COUNT(DISTINCT v.id_cupom) AS qtd_cupons,
    ROUND(SUM(v.custo_total), 2) AS custo_total
FROM fato_vendas v
WHERE v.status LIKE 'Conclu%'
GROUP BY v.cod_lojista

UNION ALL

SELECT
    'REDE',
    ROUND(SUM(valor_bruto), 2),
    ROUND(SUM(valor_liquido), 2),
    COUNT(DISTINCT id_cupom),
    ROUND(SUM(custo_total), 2)
FROM fato_vendas
WHERE status LIKE 'Conclu%';

--k5
SELECT
    ROUND(
        SUM(v.valor_liquido) /
        COUNT(DISTINCT v.id_cupom), 2
    ) AS ticket_medio,

    ROUND(
        1.0 * SUM(v.quantidade) /
        COUNT(DISTINCT v.id_cupom), 2
    ) AS itens_por_cupom,

    ROUND(
        100.0 * (SUM(v.valor_liquido) - SUM(v.custo_total)) /
        SUM(v.valor_liquido), 1
    ) AS margem_bruta_pct

FROM fato_vendas v
WHERE v.status LIKE 'Conclu%';

--outros
SELECT
    ROUND(
        SUM(v.valor_liquido) /
        COUNT(DISTINCT v.id_cupom), 2
    ) AS ticket_medio,

    ROUND(
        1.0 * SUM(v.quantidade) /
        COUNT(DISTINCT v.id_cupom), 2
    ) AS itens_por_cupom,

    ROUND(
        100.0 * (SUM(v.valor_liquido) - SUM(v.custo_total)) /
        SUM(v.valor_liquido), 1
    ) AS margem_bruta_pct

FROM fato_vendas v
WHERE v.status LIKE 'Conclu%';