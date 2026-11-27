// dim_lojista -- view dim_lojista do TechShop
let
    Fonte = Odbc.Query(
        pConexaoODBC,
        "SELECT cod_lojista, lojista, cidade, razao_social
         FROM dim_lojista"
    ),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"cod_lojista", type text},
        {"lojista", type text},
        {"cidade", type text},
        {"razao_social", type text}
    }, "en-US")
in
    Tipos