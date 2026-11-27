// fato_metas -- view fato_metas do TechShop
let
    Fonte = Odbc.Query(
        pConexaoODBC,
        "SELECT cod_lojista, ano_mes, mes_inicio, limite_cancelamento, limite_devolucao
         FROM fato_metas"
    ),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"cod_lojista", type text},
        {"ano_mes", type text},
        {"mes_inicio", type date},
        {"limite_cancelamento", type number},
        {"limite_devolucao", type number}
    }, "en-US")
in
    Tipos