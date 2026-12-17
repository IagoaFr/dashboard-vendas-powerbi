# Vendas e Devoluções de um Varejo Global de Eletrônicos · Power BI

Relatório executivo construído no **Power BI Desktop** e publicado no Power BI Service: Power Query para tratar 8 planilhas Excel, **modelo estrela** e **DAX** para KPIs, inteligência de tempo e devoluções.

**[▶ Abrir o relatório interativo](https://app.powerbi.com/view?r=eyJrIjoiYTM4NjI2MGMtYzNhYy00ODZhLWE1NmEtODhjOWI2MzU3Y2UxIiwidCI6IjJjY2NjNTE4LWUxNjUtNDE0NC1hYWQ0LTRlNWMxZjYwMjJlMiJ9)** · [Portfólio](https://iagoafr.github.io) · [LinkedIn](https://www.linkedin.com/in/iagoafranca)

![Página Análise Vendas](img/02-geral.jpg)

## Resumo executivo

**Problema de negócio.** A gestão de uma rede de lojas físicas e online, presente em quatro continentes, precisava acompanhar em um só lugar o crescimento de vendas por ano, região, canal e produto, e entender **quanto do faturamento se perde com devoluções**. Os dados estavam espalhados em 8 planilhas Excel.

**Principais descobertas** (números do próprio dashboard)

- **Crescimento forte em 2021:** faturamento de **US$ 5,98 milhões**, **174% acima de 2020**, com margem de **64,7%**. O salto começa em julho de 2021, quando o faturamento mensal passa a crescer mês a mês.
- **Concentração:** notebooks lideram o faturamento de 2021 (US$ 3,04 milhões, cerca de metade do total). A América do Norte responde por **61%** das vendas, e o canal online por **17%** dos itens vendidos.
- **Devoluções:** **2,17%** dos itens voltam, o que equivale a **US$ 433 mil** de faturamento perdido (**2,84%** do total). A marca **Vaio** tem a maior taxa, **8,33%**, quase quatro vezes a média.

**Recomendações de ação** (leitura dos dados, para a gestão avaliar)

1. Revisar com o fornecedor a qualidade dos produtos Vaio, que puxam a taxa de devolução para cima.
2. Proteger a disponibilidade de notebooks e celulares, que sustentam a maior parte do faturamento.
3. Tratar o canal online, hoje com cerca de 17% das vendas, como frente de crescimento fora da América do Norte.

## Contexto e origem dos dados

| | |
|---|---|
| **Fonte** | Base de estudo do curso **Power BI Impressionador (Hashtag Treinamentos)** |
| **Período** | Janeiro de 2020 a junho de 2022 |
| **Volume** | Cerca de 56 mil linhas de venda, 1,8 mil devoluções, 293 produtos, 306 lojas e 18 mil clientes |
| **Arquivos** | Base Vendas 2020, 2021 e 2022 · Base Devoluções · Cadastros de Produtos, Lojas, Localidades e Clientes |

**Conformidade e LGPD:** a base é fictícia e de uso educacional. As planilhas e o arquivo `.pbix` não estão neste repositório porque trazem nomes, e-mails e documentos de cadastro. Remover essas colunas do modelo está nos próximos passos.

### Dicionário de dados resumido

| Tabela | Campos principais | Observação |
|---|---|---|
| `fVendas` | Data da Venda, Ordem de Compra, SKU, ID Cliente, ID Loja, Qtd Vendida | uma linha por item vendido |
| `fDevoluções` | Data Devolução, SKU, ID Loja, Qtd Devolvida, Motivo | uma linha por devolução |
| `dProdutos` | SKU, Nome, Cor, Marca, Tipo do Produto, Preço Unitário, Custo Unitário, Ticket do Produto | Ticket: baixo até US$ 500, médio até US$ 2.000, alto acima |
| `dLojas` | ID Loja, Nome da Loja, Gerente, Tipo (Física/Online), País, Continente | país e continente vêm do cadastro de localidades |
| `dClientes` | ID Cliente, Gênero, Estado Civil, Nível Escolar, Nº Filhos, Idade, Faixa Etária | idade calculada a partir da data de nascimento |
| `dCalendario` | Datas, Ano, Mês, Trimestre, Início do Mês, Data Vigente? | tabela calculada em DAX |

**Medidas principais:** Faturamento Total, Lucro Total, % Margem de Lucro, Total Vendas, % Vendas Online, Total Devoluções, % Devoluções, Faturamento Perdido e as variações contra o ano anterior.

## Etapas técnicas

### 1. Limpeza e tratamento (Power Query)

O código M completo está em [`power-query/`](power-query).

- **Consolidação automática:** `fVendas` lê a pasta inteira (`Folder.Files`) e junta todos os arquivos que começam com "Base Vendas". Um ano novo entra só salvando a planilha na pasta.
- **Cabeçalho deslocado e linhas vazias:** em `dClientes`, colunas vazias são removidas, linhas em branco descartadas e o cabeçalho promovido.
- **Tipos de dados:** datas, inteiros e textos definidos em cada consulta. Preço e custo são corrigidos (divididos por 100) para os valores em dólar.
- **Padronização:** M/F viram Masculino/Feminino, nome e sobrenome são unidos, o nome do gerente é reorganizado e o produto é separado em nome e cor.
- **Enriquecimento:** idade calculada, faixa de ticket do produto, país e continente da loja e imagem por tipo de produto.

**Premissas adotadas**

- **Lucro:** o lucro considera uma dedução de 10% sobre o faturamento antes do custo do produto (`Faturamento × 0,9 − Custo`).
- **Comparações:** comparações com o ano anterior só aparecem com um único ano selecionado. Meses futuros sem venda são excluídos pela coluna "Data Vigente?".
- **Continente:** "Oceania" é exibido como "Austrália", como na visão do negócio.

### 2. Modelagem de dados

![Modelo estrela](img/modelo-estrela.png)

- **Esquema estrela:** duas tabelas fato (`fVendas` e `fDevoluções`) e quatro dimensões.
- **Relacionamentos:** todos de **um para muitos**, com filtro em **direção única** (da dimensão para a fato). Assim o comportamento dos filtros fica previsível e não há ambiguidade entre as duas fatos.
- **Dimensões compartilhadas:** `dCalendario`, `dProdutos` e `dLojas` filtram vendas e devoluções ao mesmo tempo, o que permite medidas como % Devoluções.
- **Calendário próprio:** a `dCalendario` é gerada em DAX a partir das datas de venda e é a base da inteligência de tempo.

### 3. Cálculos e regras de negócio (DAX)

As 32 medidas estão em [`dax/medidas.dax`](dax/medidas.dax). Alguns exemplos:

```dax
// Faturamento: o preço fica na dimensão, então SUMX percorre cada venda e busca o preço com RELATED
Faturamento Total =
SUMX ( fVendas, fVendas[Qtd Vendida] * RELATED ( dProdutos[Preço Unitario] ) )

// Lucro com a regra de negócio de 10% de dedução sobre o faturamento
Lucro Total =
SUMX (
    fVendas,
    ( fVendas[Qtd Vendida] * RELATED ( dProdutos[Preço Unitario] ) ) * 0.9
        - fVendas[Qtd Vendida] * RELATED ( dProdutos[Custo Unitario] )
)

// Crescimento contra o ano anterior: só faz sentido com um ano no filtro
% Crescimento Faturamento YoY =
VAR vFat_ano_anterior =
    CALCULATE ( [Faturamento Total], DATEADD ( dCalendario[Datas], -12, MONTH ) )
VAR vCrescimento =
    DIVIDE ( [Faturamento Total] - vFat_ano_anterior, vFat_ano_anterior )
RETURN
    IF ( HASONEVALUE ( dCalendario[Ano] ) && vCrescimento <> BLANK (), vCrescimento, "N/A" )

// Devoluções: as duas fatos se cruzam pelas dimensões compartilhadas
% Devoluções = [Total Devoluções] / [Total Vendas]
```

Também há medidas de YTD, MTD, QTD, mês anterior, `TOPN` para o produto e a loja campeões e um **parâmetro de campo** que troca a métrica da árvore de decomposição entre faturamento e vendas.

## Visualização: guia de leitura

| Página | O que responde |
|---|---|
| **Capa** | Entrada do relatório, com navegação para o dashboard |
| **Análise Vendas** | Como foi o ano? KPIs no topo (faturamento, lucro, vendas e margem com variação contra o ano anterior), evolução mensal contra o ano anterior, mix física x online, ranking por tipo de produto e matriz por continente e país |
| **Análise** | O que puxa o resultado? Árvore de decomposição por marca, tipo e produto, textos dinâmicos com o produto e a loja campeões e letreiro com o crescimento mês a mês por categoria |
| **Devoluções** | Quanto se perde e onde? Faturamento perdido, % de devoluções, evolução mensal e taxa por marca |
| **Tooltips** | Detalhes ao passar o mouse nos gráficos de vendas e devoluções |

Filtros de ano, data, país e continente e navegação por botões entre as páginas.

| Capa | Análise | Devoluções |
|---|---|---|
| ![](img/01-capa.jpg) | ![](img/03-analise.jpg) | ![](img/04-devolucoes.jpg) |

## Limitações e próximos passos

**O que falta na base**

- Não há custo de frete, logística ou marketing, então o lucro é aproximado pela regra de 10% de dedução.
- Não há metas, o que impede a comparação de meta x realizado.
- 2022 tem dados só até junho, então a comparação anual de 2022 é parcial.

**Evoluções planejadas**

- Segurança em nível de linha (RLS) por continente ou gerente de loja
- Remover do modelo as colunas pessoais de clientes e gerentes que não são usadas nos visuais
- Usar o parâmetro `Caminho` também em `fDevoluções` e `Imagens`, hoje com caminho fixo
- Desativar a data/hora automática, já que o modelo tem a própria `dCalendario`
- Habilitar o visual de mapa na página de devoluções

## Estrutura do repositório

```
├── README.md
├── power-query/   # código M de cada consulta
├── dax/           # medidas, colunas e tabelas calculadas
└── img/           # telas do relatório e diagrama do modelo
```

---

Feito por **Iago França**, Analista de Dados & BI · [Portfólio](https://iagoafr.github.io) · [LinkedIn](https://www.linkedin.com/in/iagoafranca)
