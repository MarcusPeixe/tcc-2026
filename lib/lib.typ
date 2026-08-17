// ============================================================================
// classic-psg — porte 1:1 do modelo LaTeX abntex2psg (PSG-EACH-USP)
// API pública em inglês; usar via namespace: #import "@preview/classic-psg:0.1.0" as psg
// ============================================================================

#import "biblio.typ": _blue, cite, prose, references, bibliography, register-bib

// Pacotes do ecossistema integrados ao template (re-exportados via namespace):
//   psg.lq      → lilaq  (gráficos de dados, dentro de psg.figure)
//   psg.cetz    → cetz   (desenho/diagramas, dentro de psg.figure)
// glossy/codly/cheq agem por show-rule no corpo (ver plan()).
#import "@preview/glossy:0.9.2" as glossy
#import "@preview/codly:1.3.0" as codly
#import "@preview/cheq:0.4.0": checklist
#import "@preview/lilaq:0.6.0" as lq
#import "@preview/cetz:0.5.2" as cetz

#let cm-dash = "\u{2002}\u{2013}\u{2002}" // " – " (espaco-en + travessao + espaco-en)

// Modo da pos-textual: none | "appendix" | "annex". Os marcadores #appendix /
// #anexo trocam o modo e zeram o contador de headings; os show-rules a seguir
// renderizam os headings nativos (=, ==, ===) como "Apendice A – ...", "1", "1.1".
#let _backmatter = state("psg-backmatter", none)
#let _back-rotulo = modo => if modo == "appendix" { "Apêndice" } else { "Anexo" }

#let _heading-numbering = (..nums) => {
  let n = nums.pos()
  if n.len() <= 3 { numbering("1.1.1", ..n) }
}

#let _chapter-mark(loc) = {
  // capitulos numerados + back-matter (apendice/anexo/referencias, outlined);
  // exclui pre-textuais (outlined:false), que nao tem cabecalho.
  let chaps = query(heading.where(level: 1)).filter(h => (
    h.location().page() <= loc.page() and (h.numbering != none or h.outlined == true)
  ))
  if chaps.len() == 0 { return none }
  let h = chaps.last()
  let modo = _backmatter.at(h.location())
  if modo != none {
    let letra = numbering("A", counter(heading).at(h.location()).first())
    [#_back-rotulo(modo) #letra#cm-dash#h.body]
  } else if h.numbering != none {
    let num = numbering("1", ..counter(heading).at(h.location()))
    [Capítulo #num. #h.body]
  } else {
    h.body
  }
}

// Conteudo "single space" (resumo, fontes, ficha, citacoes, referencias).
#let _single(body) = {
  set par(leading: 0.65em, spacing: 0.65em)
  body
}

// ---------------------------------------------------------------------------
// ILUSTRACOES: source, figure, table, frame, algorithm
// ---------------------------------------------------------------------------

// Replica p{Xin}+\tabcolsep do LaTeX: largura dada = texto; soma 12pt (6pt/lado).
#let _addsep(columns) = if type(columns) == array {
  columns.map(c => if type(c) == length { c + 12pt } else { c })
} else { columns }

// Linha "Fonte – ..." abaixo da ilustracao (tam. 10, centralizada, simples).
#let _src(body) = {
  set text(size: 10pt)
  set par(leading: 0.6em, first-line-indent: 0pt, justify: false)
  v(3pt, weak: true)
  align(center, [Fonte#cm-dash#body])
}
#let source = _src

// Fonte "elaborado pelo autor": reaproveita author/date definidos em plan().
//   source: auto       -> "Fonte – <author>, <date>"
//   source: none       -> sem linha de fonte
//   source: <conteúdo> -> "Fonte – <conteúdo>" (ex.: citação a outro trabalho)
#let _self-source = state("psg-self-source", none)
#let _render-source(src) = if src == none {} else if src == auto {
  context {
    let s = _self-source.get()
    if s != none { _src(s) }
  }
} else {
  _src(src)
}

// "Nome do Autor, ano" — a mesma fonte que `source: auto` usa, exposta para uso
// inline (ex.: #psg.myself, ou source: psg.myself).
#let myself = context _self-source.get()

#let figure(body, caption: none, source: auto, placement: none) = std.figure(
  {
    body
    _render-source(source)
  },
  caption: caption,
  kind: image,
  supplement: [Figura],
  placement: placement,
)

#let table(
  caption: none,
  source: auto,
  columns: auto,
  align: auto,
  header: none,
  ..rows,
) = std.figure(
  {
    std.table(
      columns: _addsep(columns),
      align: align,
      stroke: none,
      inset: (x: 6pt, y: 3pt),
      std.table.hline(stroke: 0.6pt),
      ..if header != none {
        (std.table.header(..header), std.table.hline(stroke: 0.6pt))
      } else { () },
      ..rows.pos().flatten(),
      std.table.hline(stroke: 0.6pt),
    )
    _render-source(source)
  },
  caption: caption,
  kind: std.table,
  supplement: [Tabela],
  placement: none,
)

#let frame(
  caption: none,
  source: auto,
  columns: auto,
  align: auto,
  header: none,
  ..rows,
) = std.figure(
  {
    std.table(
      columns: _addsep(columns),
      align: align,
      stroke: 0.5pt,
      inset: (x: 6pt, y: 3pt),
      ..if header != none { (std.table.header(..header),) } else { () },
      ..rows.pos().flatten(),
    )
    _render-source(source)
  },
  caption: caption,
  kind: "frame",
  supplement: [Quadro],
  placement: none,
)

// Algorithm: caixa com regua acima/abaixo e linhas numeradas.
// (a norma permite leve diferenca para ilustracoes do tipo algoritmo/codigo)
#let algorithm(caption: none, source: auto, ..lines) = std.figure(
  block(width: 100%, breakable: false, {
    set text(size: 12pt)
    set par(leading: 0.7em, first-line-indent: 0pt, justify: false)
    line(length: 100%, stroke: 0.8pt)
    v(3pt)
    let ls = lines.pos()
    grid(
      columns: (auto, 1fr),
      column-gutter: 0.8em,
      row-gutter: 0.35em,
      align: (right, left),
      ..ls.enumerate().map(((i, l)) => (text(size: 10pt)[#(i + 1):], l)).flatten(),
    )
    v(3pt)
    line(length: 100%, stroke: 0.8pt)
    _render-source(source)
  }),
  caption: caption,
  kind: "algorithm",
  supplement: [Algoritmo],
  placement: none,
)

// Código-fonte: listagem com legenda "Código N –"; o codly estiliza o raw block
// (números de linha etc.) — ver codly-init em plan().
#let code(body, caption: none, source: auto) = std.figure(
  {
    body
    _render-source(source)
  },
  caption: caption,
  kind: "code",
  supplement: [Código],
  placement: none,
)

// Citação direta longa (>3 linhas): recuo de 4cm, fonte 10, espaçamento simples,
// sem aspas, justificada; `citation` opcional ao final (ex.: prose/cite ou (AUTOR, ano, p. X)).
#let quote(body, citation: none) = block(width: 100%, inset: (left: 4cm), {
  set text(size: 10pt)
  set par(leading: 0.65em, spacing: 0.65em, first-line-indent: 0pt, justify: true)
  body
  if citation != none { [ #citation] }
})

// Theme do glossy que reproduz o grid 2-col da "Lista de abreviaturas e siglas".
// (entry.label precisa ser emitido para os @sigla do texto linkarem na lista)
#let _sigla-theme = (
  section: (title, body) => body,
  group: (name, index, total, body) => body,
  entry: (entry, index, total) => block(below: 1em, grid(
    columns: (3.5em, 1fr),
    column-gutter: 1cm,
    [#entry.short#entry.label], entry.long,
  )),
)

// ---------------------------------------------------------------------------
// APENDICES E ANEXOS (marcadores; usam os headings nativos do Typst)
// ---------------------------------------------------------------------------

// Marcadores: trocam o modo da pos-textual e reiniciam o contador de headings
// (letra A,B,C por novo capitulo; "1"/"1.1" por seção interna). Apos o marcador,
// escreve-se = / == / === normalmente; os show-rules cuidam da formatação ABNT.
#let appendix = {
  _backmatter.update("appendix")
  counter(heading).update((0,))
}
#let annex = {
  _backmatter.update("annex")
  counter(heading).update((0,))
}

// cite / prose / references: ver biblio.typ (motor próprio ABNT).

// ---------------------------------------------------------------------------
// PRE-TEXTUAIS
// ---------------------------------------------------------------------------

// Logo-placeholder neutro (capelo academico) desenhado so com cetz — evita
// embarcar a marca da USP no pacote. O consumidor sobrescreve com logo: "<path>".
//   logo: <conteudo> -> renderiza como esta;  logo: "<path>" -> image(...).
#let _logo(fill: luma(45%)) = {
  let c = fill // cetz.draw exporta `fill`/`stroke`; capturamos a cor antes do import
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    // moldura tracejada — sinaliza "placeholder, substituir"
    rect((-1.35, -1.35), (1.35, 1.35), radius: 0.2, stroke: (paint: c, thickness: 1pt, dash: "dashed"))
    content((0, 0.3), text(fill: c, weight: "bold", size: 10pt, tracking: 1.5pt)[LOGOTIPO])
    content((0, -0.35), text(fill: c, weight: "bold", size: 14pt, tracking: 2pt)[USP])
  })
}
#let logo = _logo

#let _capa(logo, instituicao, document-type, autor, titulo, local, data) = [
  #set align(center)
  #set par(leading: 1.1em, first-line-indent: 0pt, justify: false)
  #set text(size: 12pt)
  #v(90pt)
  #grid(
    columns: (1fr, auto),
    align: center + horizon,
    if type(logo) == str {
      image(logo, width: 2.7cm)
    } else if logo != none {
      logo
    },
    instituicao,
  )
  #v(4cm)
  #autor
  #v(5cm)
  *#document-type*
  #v(0.5cm)
  *#titulo*
  #v(1fr)
  #local

  #data
  #v(1cm)
]

#let _folha-de-rosto(autor, titulo, preambulo, orientador, coorientador, local, data) = [
  #set align(center)
  #set par(leading: 1.1em, first-line-indent: 0pt, justify: false)
  #set text(size: 12pt)
  #autor
  #v(1fr)
  *#titulo*
  #v(1fr)
  // preambulo: bloco de meia largura, alinhado a direita, justificado, simples
  #align(left, pad(left: 50%, _single[
    #set par(justify: true, leading: 0.65em, spacing: 1.3em)
    #preambulo
    #v(2em)
    #orientador
    #if coorientador != none [
      #v(0.5em)
      #coorientador
    ]
  ]))
  #v(1.1fr)
  #local

  #data
  #v(1cm)
]

#let _ficha(ficha) = {
  if ficha == none { return }
  page(margin: 0cm, header: none, footer: none, {
    if type(ficha) == str {
      image(ficha, width: 100%, height: 100%, fit: "contain")
    } else { ficha }
  })
}

// ---------------------------------------------------------------------------
// TEMPLATE PRINCIPAL
// ---------------------------------------------------------------------------

// Divide "Título: subtítulo" em (título, subtítulo); sem ":", subtítulo é none.
#let _split-title(t) = if type(t) == str and ":" in t {
  let i = t.position(":")
  (t.slice(0, i).trim(), t.slice(i + 1).trim())
} else { (t, none) }

// Referência ABNT da própria obra (gerada para o resumo/abstract quando citation: auto).
#let _work-reference(name, title, year, unit, degree, institution, location, defense) = context {
  let folhas = counter(page).final().first()
  let (main, sub) = _split-title(title)
  let titulo = if sub != none { [*#main*: #sub] } else { [*#main*] }
  [#name. #titulo. #year. #folhas #unit #degree -- #institution, #location, #defense.]
}

#let plan(
  title: "Título do trabalho: subtítulo do trabalho",
  document-type: "Plano de Atividades de PSG",
  author: (given: "Fulano de", surname: "Tal"),
  institution: [
    *UNIVERSIDADE DE SÃO PAULO*

    ESCOLA DE ARTES, CIÊNCIAS E HUMANIDADES

    GRADUAÇÃO EM SISTEMAS DE INFORMAÇÃO
  ],
  location: "São Paulo",
  date: "2015",
  defense-year: none,
  degree: [Dissertação (Mestrado em Ciências)],
  institution-ref: [Escola de Artes, Ciências e Humanidades, Universidade de São Paulo],
  self-source: auto,
  logo: _logo(),
  preamble: none,
  advisor: [Orientador: Prof. Dr. Fulano de Tal],
  co-advisor: none,
  abstract: none,
  group-project-specifities: none,
  keywords: none,
  modality: none,
  bibliography: none,
  validate: true,
  body,
) = {
  // ---- Autor: nome para exibição e forma invertida da referência ----------
  let _author-str = if type(author) == dictionary { author.given + " " + author.surname } else { author }
  let _author-cite = if type(author) == dictionary { [#upper(author.surname), #author.given] } else { [#author] }
  let _defense = if defense-year != none { defense-year } else { date }

  // ---- Referência da própria obra (citation: auto por padrão) -------------
  let _resolve-cit(part) = {
    if part == none { return none }
    let c = part.at("citation", default: auto)
    if c == none { return none }
    if c != auto { return c }
    _work-reference(_author-cite, title, date, "f.", degree, institution-ref, location, _defense)
  }
  let _cit = _resolve-cit(abstract)

  // ---- Validação dos elementos obrigatórios (ABNT) ------------------------
  if validate {
    let req(cond, nome) = assert(
      cond,
      message: "Elemento obrigatório ausente: " + nome + " (use validate: false para desativar).",
    )
    req(title not in (none, ""), "título")
    req(_author-str not in (none, ""), "autor")
    req(advisor != none, "orientador (advisor)")
    req(abstract != none, "resumo (abstract)")
    req(keywords != none, "palavras-chave (keywords)")
    req(modality != none, "modalidade (modality)")
    req(bibliography != none, "referências (bibliography)")
  }

  // ---- Metadados do PDF: palavras-chave (arrays) e data (ano) -------------
  let _doc-keywords = ()
  if type(keywords) == array { _doc-keywords += keywords }
  let _doc-date = if type(date) == str and date.match(regex("^\\d{4}$")) != none {
    datetime(year: int(date), month: 1, day: 1)
  } else { auto }

  // ---- Estilos globais ----------------------------------------------------
  set page(
    paper: "a4",
    margin: (left: 3cm, right: 2cm, top: 3cm, bottom: 2cm),
    header-ascent: 1cm,
    header: context {
      let loc = here()
      let pg = loc.page()
      let mark = _chapter-mark(loc)
      if mark == none { return } // pre-textual: sem cabecalho
      set text(size: 10pt)
      let chap-here = query(heading.where(level: 1)).filter(h => h.location().page() == pg)
      if chap-here.len() > 0 {
        align(right, counter(page).display())
        return
      }
      grid(
        columns: (1fr, auto),
        align: (left + bottom, right + bottom),
        mark, counter(page).display(),
      )
      v(-0.4em)
      line(length: 100%, stroke: 0.4pt)
    },
  )
  set text(font: "New Computer Modern", size: 12pt, lang: "pt", region: "br", hyphenate: true)
  set document(title: title, author: _author-str, keywords: _doc-keywords, date: _doc-date)
  set math.equation(numbering: "(1)")
  set par(
    leading: 1.1em,
    spacing: 1.1em,
    first-line-indent: (amount: 1.25cm, all: true),
    justify: true,
  )
  set heading(numbering: _heading-numbering)

  // ---- Ilustracoes: legenda acima, separador travessao --------------------
  set std.figure(gap: 0.6em)
  set std.figure.caption(separator: cm-dash, position: top)
  show std.figure.caption: it => {
    set text(size: 12pt)
    set par(leading: 0.6em, first-line-indent: 0pt, spacing: 0.6em)
    layout(size => context {
      let number = it.counter.display(it.numbering)
      let is-alg = it.kind == "algorithm"
      let label = if is-alg { strong[#it.supplement #number] } else { [#it.supplement #number#cm-dash] }
      let gap = if is-alg { [ ] } else { [] }
      let full = label + gap + it.body
      if measure(full).width <= size.width {
        align(center, full)
      } else {
        set par(hanging-indent: measure(label + gap).width, justify: true)
        full
      }
    })
  }

  show heading.where(level: 1): it => context {
    // pagebreak(weak: true)
    set text(size: 12pt, weight: "bold")
    set par(first-line-indent: 0pt, justify: false, leading: 0.93em)
    let modo = _backmatter.at(it.location())
    block(above: 30pt, below: 22pt, width: 100%, {
      if modo != none {
        let letra = numbering("A", counter(heading).at(it.location()).first())
        align(center, [#_back-rotulo(modo) #letra#cm-dash#it.body])
      } else if it.numbering == none {
        align(center, it.body)
      } else { it }
    })
  }
  show heading.where(level: 2): it => context {
    set text(size: 12pt, weight: "regular", style: "italic")
    set par(first-line-indent: 0pt, justify: false, leading: 0.93em)
    let modo = _backmatter.at(it.location())
    if modo != none {
      let n = numbering("1", counter(heading).at(it.location()).at(1))
      block(above: 32pt, below: 22pt, [#n #it.body])
    } else {
      block(above: 32pt, below: 22pt, it)
    }
  }
  show heading.where(level: 3): it => context {
    set text(size: 12pt, weight: "regular", style: "normal")
    set par(first-line-indent: 0pt, justify: false, leading: 0.93em)
    let modo = _backmatter.at(it.location())
    if modo != none {
      let nums = counter(heading).at(it.location())
      let n = numbering("1.1", nums.at(1), nums.at(2))
      block(above: 32pt, below: 22pt, [#n #it.body])
    } else {
      block(above: 32pt, below: 22pt, it)
    }
  }

  // ---- Pacotes integrados (show-rules de documento) -----------------------
  // glossy: habilita @sigla (expande na 1ª menção); codly: estiliza raw blocks;
  // cheq: listas "- [ ]"/"- [x]" viram caixas. glossy só se houver siglas.
  // let _glossy-init = if acronyms != none { glossy.init-glossary.with(acronyms) } else { it => it }
  // show: _glossy-init
  show: codly.codly-init.with()
  show: checklist

  // título de elemento pré-textual (centralizado, negrito, sem numeração)
  let pre-titulo(nome) = heading(level: 1, numbering: none, outlined: false, bookmarked: true, nome)

  // ---- Registra a fonte .bib para o motor de citações/referências ---------
  if bibliography != none { register-bib(bibliography) }

  // Fonte padrão das ilustrações: "<author>, <date>" (ou self-source explícito).
  _self-source.update(if self-source == auto { [#_author-str, #date] } else { self-source })

  // ---- CAPA (nao contada) -------------------------------------------------
  // Nome do autor em caixa alta na capa e na folha de rosto (convenção ABNT).
  _capa(logo, institution, document-type, upper(_author-str), title, location, date)
  counter(page).update(0)
  pagebreak()

  // ---- FOLHA DE ROSTO (= pagina 1) ----------------------------------------
  _folha-de-rosto(upper(_author-str), title, preamble, advisor, co-advisor, location, date)
  pagebreak()

  // ---- RESUMO -------------------------------------------------------------
  _single[
    #set par(first-line-indent: 0pt, spacing: 18pt)
    #if abstract != none [
      *Resumo:* #abstract
    ]

    #if group-project-specifities != none [
      *Especificidade do trabalho em grupo:* #group-project-specifities
    ]

    #if type(keywords) == array [
      *Palavras-chave:*
      #list(..keywords)
    ] else if keywords != none [
      *Palavras-chave:*
      #keywords
    ]

    #if modality != none [
      *Modalidade:*
      #modality
    ]
  ]

  pagebreak()

  // ---- ELEMENTOS TEXTUAIS -------------------------------------------------
  body
}
