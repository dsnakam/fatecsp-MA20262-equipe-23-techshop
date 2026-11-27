// fato_vendas -- view fato_vendas do TechShop
let
    Fonte = Odbc.Query(
        pConexaoODBC,
        "SELECT id_cupom, data, hora, cod_lojista, cod_produto,
                quantidade, valor_unit, desconto, valor_bruto,
                valor_liquido, custo_total, pagamento, canal, status, turno
         FROM fato_vendas"
    ),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"id_cupom", type text},
        {"data", type date},
        {"hora", type time},
        {"cod_lojista", type text},
        {"cod_produto", type text},
        {"quantidade", Int64.Type},
        {"valor_unit", Currency.Type},
        {"desconto", Currency.Type},
        {"valor_bruto", Currency.Type},
        {"valor_liquido", Currency.Type},
        {"custo_total", Currency.Type},
        {"pagamento", type text},
        {"canal", type text},
        {"status", type text},
        {"turno", type text}
    }, "en-US")
in
    Tipos