-- =============================================================
-- O script pode ser reexecutado: ele esvazia as tabelas antes.
-- =============================================================
PRAGMA foreign_keys = ON;
-- 0) Limpeza para reexecução (ordem inversa das FKs)
DELETE FROM item_cupom;
DELETE FROM cupom;
DELETE FROM meta_mensal;
DELETE FROM produto;
DELETE FROM lojista;
DELETE FROM calendario;

-- 1) calendario: um dia por linha, de 01/01 a 30/06/2026
INSERT INTO calendario
(data, ano, mes, nome_mes, ano_mes, mes_inicio, trimestre,
dia_semana, nome_dia, fim_de_semana, feriado)
WITH RECURSIVE dias(d) AS (
SELECT DATE('2026-01-01')
UNION ALL
SELECT DATE(d, '+1 day') FROM dias WHERE d < '2026-06-30'
)
SELECT
d,
CAST(SUBSTR(d, 1, 4) AS INT),
CAST(SUBSTR(d, 6, 2) AS INT),
CASE CAST(SUBSTR(d, 6, 2) AS INT)
WHEN 1 THEN 'Janeiro' WHEN 2 THEN 'Fevereiro' WHEN 3 THEN 'Março'
WHEN 4 THEN 'Abril' WHEN 5 THEN 'Maio' WHEN 6 THEN 'Junho'
WHEN 7 THEN 'Julho' WHEN 8 THEN 'Agosto' WHEN 9 THEN 'Setembro'
WHEN 10 THEN 'Outubro' WHEN 11 THEN 'Novembro' ELSE 'Dezembro' END,
SUBSTR(d, 1, 7),
SUBSTR(d, 1, 7) || '-01',
'T' || ((CAST(SUBSTR(d, 6, 2) AS INT) + 2) / 3),
(CAST(STRFTIME('%w', d) AS INT) + 6) % 7 + 1,
CASE CAST(STRFTIME('%w', d) AS INT)
WHEN 0 THEN 'domingo' WHEN 1 THEN 'segunda-feira'
WHEN 2 THEN 'terça-feira' WHEN 3 THEN 'quarta-feira'
WHEN 4 THEN 'quinta-feira' WHEN 5 THEN 'sexta-feira'
ELSE 'sábado' END,
CASE WHEN STRFTIME('%w', d) IN ('0', '6') THEN 'Sim' ELSE 'Não' END,
-- feriados PROVISÓRIOS (os mesmos de lst_Feriados da Etapa 3)
CASE WHEN d IN ('2026-01-01', '2026-04-03', '2026-04-21', '2026-05-01')
THEN 'Sim' ELSE 'Não' END
FROM dias;

-- 2) filial (Lat/Long vêm com vírgula decimal: -23,55)
INSERT INTO lojista (
    cod_lojista,
    nome,
    razao_social,
    cidade
)
SELECT
    TRIM(Cod_Lojista),
    TRIM(Lojista),
    TRIM(Razao_Social),
    TRIM(Cidade)
FROM stg_lojista;

-- 3) produto (valores podem vir como "R$ 6,50" ou "6,50")
INSERT INTO produto (
    cod_produto,
    nome,
    categoria,
    preco_ref,
    custo
)
SELECT
    TRIM(Cod_Produto),
    TRIM(Produto),

    CASE
        WHEN TRIM(Categoria) = '�udio' THEN 'Áudio'
        WHEN TRIM(Categoria) = 'Perif�ricos' THEN 'Periféricos'
        WHEN TRIM(Categoria) = 'Acess�rios' THEN 'Acessórios'
        ELSE TRIM(Categoria)
    END,

    CAST(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(Preco_Ref),
        'R$', ''), ' ', ''), '.', ''), ',', '.') AS DECIMAL(6,2)),

    CAST(REPLACE(REPLACE(REPLACE(REPLACE(TRIM(Custo),
        'R$', ''), ' ', ''), '.', ''), ',', '.') AS DECIMAL(6,2))

FROM stg_produto;

-- 4) cupom
INSERT INTO cupom (
    id_cupom,
    cod_lojista,
    data_pedidos,
    hora_pedidos,
    pagamento,
    canal
)
SELECT DISTINCT
    TRIM(ID_Pedido),
    TRIM(Cod_Lojista),

    SUBSTR(TRIM(Data_Pedido), 7, 4) || '-' ||
    SUBSTR(TRIM(Data_Pedido), 4, 2) || '-' ||
    SUBSTR(TRIM(Data_Pedido), 1, 2),

    '00:00:00',

    NULL,

    TRIM(Canal)

FROM stg_pedidos;

-- 6) meta_mensal

INSERT INTO meta_mensal (
    cod_lojista,
    ano_mes,
    limite_cancelamento,
    limite_devolucao
)
SELECT
    TRIM(Cod_Lojista),
    SUBSTR(TRIM(Mes_Inicio), 7, 4) || '-' ||
    SUBSTR(TRIM(Mes_Inicio), 4, 2),
    CAST(REPLACE(TRIM(Limite_Cancelamento), ',', '.') AS DECIMAL(5,3)),
    CAST(REPLACE(TRIM(Limite_Devolucao), ',', '.') AS DECIMAL(5,3))
FROM stg_metas;