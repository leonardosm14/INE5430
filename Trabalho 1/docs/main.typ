// Formatação do documento
#set page(paper: "a4", margin: 2.5cm)
#set par(justify: true, leading: 1em, first-line-indent: (amount: 1.5em, all: true))
#set text(font: "New Computer Modern", lang: "pt")
#set heading(numbering: "1.")
#show heading: set block(above: 2.5em, below: 1.5em)
#show link: set text(fill: blue.darken(50%))
#show figure: it => {
  if it.has("caption") {
    it.caption
  }
  it.body
}
#set math.equation(numbering: "1.")

// Folha de capa
#include "capa.typ"
#pagebreak()

// Sumário
#outline(title: [Sumário])
#pagebreak()

// Numeração de página
#counter(page).update(1)
#set page(numbering: "1")

// Seções
#include "sec/intro.typ"

#include "sec/a_star.typ"

#pagebreak()
#include "sec/minmax.typ"

#pagebreak()
= Uso de Inteligência Artificial Generativa

Este trabalho fez uso de Inteligência Artificial Generativa, conforme a @tab_ia.

#align(center)[#block(breakable: false)[
  #figure(
    table(
      columns: 3,
      align: (left, left, left),
      table.header([*Ferramenta*], [*Onde foi usada*], [*Finalidade*]),
      [Claude Code (Sonnet)], [Parte 1, código do A\*], [Refatorar código],
      [Claude Code (Sonnet)], [Parte 1, heurística proposta], [Validar e aprimorar lógica matemática],
      [Claude Code (Sonnet)], [Parte 1, relatório], [Redação de texto e formatação do relatório],
      [Claude Opus 5.5 (Claude Code)], [Parte 2, `script.js`], [Implementação em JavaScript da utilidade, da $H_1$ e do painel de análise],
      [Claude Opus 5.5 (Claude Code)], [Parte 2, conferência da utilidade e da $H_1$], [Conferir se a fórmula pensada para $H_1$ e utilidade é válida],
      [Claude Opus 5.5 (Claude Code)], [Parte 2, relatório], [Revisão do texto e formatação],
    ),
    kind: table,
    caption: [Uso de IA generativa no trabalho],
  ) <tab_ia>
]]

Todas decisões de projeto, todavia, foram feitas, discutidas e validadas pelos autores.

#bibliography("refs.bib", title: "Referências Bibliográficas", style: "associacao-brasileira-de-normas-tecnicas")