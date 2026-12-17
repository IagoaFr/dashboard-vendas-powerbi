let
    Fonte = Excel.Workbook(File.Contents(Caminho & "\Cadastro Localidades.xlsx"), null, true),
    Plan1_Sheet = Fonte{[Item="Plan1",Kind="Sheet"]}[Data],
    #"Cabeçalhos Promovidos" = Table.PromoteHeaders(Plan1_Sheet, [PromoteAllScalars=true]),
    #"Tipo Alterado" = Table.TransformColumnTypes(#"Cabeçalhos Promovidos",{{"ID Localidade", Int64.Type}, {"País", type text}, {"Continente", type text}})
in
    #"Tipo Alterado"
