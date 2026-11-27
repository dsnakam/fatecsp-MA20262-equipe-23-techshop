// dim_produto -- view dim_produto do TechShop
let
    Fonte = Odbc.Query(
        pConexaoODBC,
        "SELECT cod_produto, produto, categoria, preco_ref, custo
         FROM dim_produto"
    ),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"cod_produto", type text},
        {"produto", type text},
        {"categoria", type text},
        {"preco_ref", Currency.Type},
        {"custo", Currency.Type}
    }, "en-US")
in
    Tipos