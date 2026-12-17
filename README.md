# Dashboard de Vendas · Power BI

Relatório executivo de vendas construído no **Power BI Desktop** e publicado no Power BI Service. Os dados vêm de planilhas Excel, tratadas no **Power Query**, organizadas em um **modelo estrela** e analisadas com **DAX**.

**[▶ Abrir o relatório interativo](https://app.powerbi.com/view?r=eyJrIjoiYTM4NjI2MGMtYzNhYy00ODZhLWE1NmEtODhjOWI2MzU3Y2UxIiwidCI6IjJjY2NjNTE4LWUxNjUtNDE0NC1hYWQ0LTRlNWMxZjYwMjJlMiJ9)** · [Portfólio](https://iagoafr.github.io)

![Página Análise Vendas](img/02-geral.jpg)

## O relatório

| Página | O que mostra |
|---|---|
| **Capa** | Entrada com navegação para o dashboard |
| **Análise Vendas** | Faturamento, lucro, vendas e margem com variação contra o ano anterior; faturamento mensal atual x ano anterior; mix loja física x online; ranking por tipo de produto; matriz por continente e país |
| **Análise** | Árvore de decomposição (marca → tipo → produto) com parâmetro para trocar entre faturamento e vendas; textos dinâmicos com o produto e a loja que mais vendem; letreiro com o crescimento mês a mês por categoria |
| **Devoluções** | Faturamento perdido, total e % de devoluções, evolução mensal e % de devolução por marca |
| **Tooltips** | Páginas de dica de ferramenta para vendas e devoluções |

As páginas têm filtros (ano, data, país e continente) e navegação por botões entre elas.

| Capa | Análise | Devoluções |
|---|---|---|
| ![](img/01-capa.jpg) | ![](img/03-analise.jpg) | ![](img/04-devolucoes.jpg) |

## Modelo de dados

Modelo estrela com duas tabelas fato e quatro dimensões:

```mermaid
erDiagram
    dCalendario ||--o{ fVendas : "Datas → Data da Venda"
    dCalendario ||--o{ fDevolucoes : "Datas → Data Devolução"
    dProdutos ||--o{ fVendas : SKU
    dProdutos ||--o{ fDevolucoes : SKU
    dLojas ||--o{ fVendas : "ID Loja"
    dLojas ||--o{ fDevolucoes : "ID Loja"
    dClientes ||--o{ fVendas : "ID Cliente"
```

| Tabela | Origem | Conteúdo |
|---|---|---|
| `fVendas` | Base Vendas 2020, 2021 e 2022 | data, pedido, produto, cliente, loja e quantidade |
| `fDevoluções` | Base Devoluções | data, loja, produto, quantidade e motivo |
| `dProdutos` | Cadastro Produtos + Imagens | nome, cor, marca, tipo, preço, custo, faixa de ticket e imagem |
| `dLojas` | Cadastro Lojas + Localidades | loja, gerente, colaboradores, tipo, país e continente |
| `dClientes` | Cadastro Clientes | nome, gênero, escolaridade, estado civil, filhos e idade |
| `dCalendario` | Tabela calculada em DAX | datas do primeiro ao último ano de vendas, mês, trimestre e início do mês |

## Power Query

O código M de cada consulta está em [`power-query/`](power-query). Destaques:

- **Consolidação de planilhas:** `fVendas` lê a pasta inteira (`Folder.Files`) e combina todos os arquivos que começam com "Base Vendas". Um ano novo entra no relatório só salvando a planilha na pasta.
- **Parâmetro de caminho:** a pasta de origem fica no parâmetro `Caminho`, usado pelas consultas.
- **dClientes:** remove colunas e linhas vazias, promove o cabeçalho, troca M/F por Masculino/Feminino, junta nome e sobrenome e calcula a idade.
- **dProdutos:** corrige preço e custo, separa nome e cor do produto, cria a faixa de ticket (baixo, médio, alto) e traz a imagem do tipo de produto.
- **dLojas:** extrai o nome da loja, reorganiza o nome do gerente e traz país e continente do cadastro de localidades.

## DAX

As medidas estão em [`dax/medidas.dax`](dax/medidas.dax), as colunas calculadas em [`dax/colunas-calculadas.dax`](dax/colunas-calculadas.dax) e as tabelas calculadas em [`dax/tabelas-calculadas.dax`](dax/tabelas-calculadas.dax).

- **Base:** faturamento e lucro com `SUMX` + `RELATED`. O lucro considera 10% de dedução sobre o faturamento antes do custo.
- **Inteligência de tempo:** YTD, MTD, QTD, mês anterior, ano anterior e crescimento MoM e YoY com `DATEADD`, `DATESYTD` e `TOTALYTD`. As medidas de crescimento mostram "N/A" quando não há um único ano selecionado (`HASONEVALUE`).
- **Ranking:** produto e loja que mais vendem com `TOPN`, usados nos textos dinâmicos.
- **Devoluções:** total, % de devolução e faturamento perdido.
- **Calendário:** `dCalendario` criada com `CALENDAR` a partir das datas de venda, com a coluna "Data Vigente?" para não comparar meses sem dados.
- **Parâmetro de campo:** permite trocar a métrica da árvore de decomposição entre faturamento e vendas.

## Próximas melhorias

- Usar o parâmetro `Caminho` também em `fDevoluções` e em `Imagens`, que hoje têm o caminho completo escrito na consulta
- Desativar a opção de data/hora automática, já que o modelo tem a própria `dCalendario`
- Remover do modelo as colunas pessoais de clientes e gerentes que não são usadas nos visuais
- Habilitar o visual de mapa na página de devoluções

## Sobre os dados

Base do curso **Power BI Impressionador (Hashtag Treinamentos)**. As planilhas e o arquivo `.pbix` não estão no repositório por conterem dados de cadastro.

---

Feito por **Iago França**, Analista de Dados & BI · [Portfólio](https://iagoafr.github.io) · [LinkedIn](https://www.linkedin.com/in/iagoafranca)
