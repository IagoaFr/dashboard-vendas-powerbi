let
    Fonte = Excel.Workbook(File.Contents("C:\...\Dados\Imagens (IMGBB).xlsx"), null, true),
    Plan1_Sheet = Fonte{[Item="Plan1",Kind="Sheet"]}[Data],
    #"Tipo Alterado" = Table.TransformColumnTypes(Plan1_Sheet,{{"Column1", type text}, {"Column2", type text}}),
    #"Preenchido Acima" = Table.FillUp(#"Tipo Alterado",{"Column1"}),
    #"Cabeçalhos Promovidos" = Table.PromoteHeaders(#"Preenchido Acima", [PromoteAllScalars=true]),
    #"Tipo Alterado1" = Table.TransformColumnTypes(#"Cabeçalhos Promovidos",{{"Tipo do Produto", type text}, {"Imagem", type text}})
in
    #"Tipo Alterado1"
