let
    Fonte = (Parâmetro1 as binary) => let
    Fonte = Excel.Workbook(Parâmetro1, null, true),
    Plan1_Sheet = Fonte{[Item="Plan1",Kind="Sheet"]}[Data],
    #"Cabeçalhos Promovidos" = Table.PromoteHeaders(Plan1_Sheet, [PromoteAllScalars=true])
in
    #"Cabeçalhos Promovidos"
in
    Fonte
