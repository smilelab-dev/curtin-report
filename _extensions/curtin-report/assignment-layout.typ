#import "utils.typ": *

#let assignment(
  title: [],
  author: (),
  student-id: [],
  date: none,
  unit-code: [],
  unit-name: [],
  citation-style: "ieee",
  university-logo: none,
  used-ai: none,
  body
) = {
  // Shared States
  let in-appendix = state("in-appendix", false)
  let appendix-started = state("appendix-started", false)

  // Document metadata
  set document(author: author, title: title)

  // Global heading rule: handles unnumbered titles and Level 1 Styling
  show heading: it => {
    // Recursion guard: if it's already unnumbered, just render it
    if it.numbering == none and it.level > 1 { return it }

    let txt = content-to-string(it.body)
    let unnumbered-titles = ("References", "Bibliography", "Abstract", "Declaration", "List of Figures", "List of Tables", "Declaration of Use of Artificial Intelligence")
    let is-special = unnumbered-titles.any(u => txt.contains(u))

    if it.level == 1 {
      // Appendix state management
      if txt.contains("Appendix") or txt.contains("Anhang") {
        in-appendix.update(true)
        context { if not appendix-started.get() { counter(heading).update(0); appendix-started.update(true) } }
      } else if not is-special {
        in-appendix.update(false)
      }

      v(1em)
      if is-special and it.numbering != none {
        heading(it.body, numbering: none, level: 1, outlined: it.outlined)
      } else {
        it
      }
      v(0.6em)
    } else {
      if is-special and it.numbering != none {
        heading(it.body, numbering: none, level: it.level, outlined: it.outlined)
      } else {
        it
      }
    }
  }

  // Heading Numbering Logic
  set heading(numbering: (..nums) => {
    let n = nums.pos()
    context {
      if in-appendix.get() {
        if n.len() == 1 { "A" + numbering("1", ..n) }
        else { "A" + numbering("1.1", ..n) }
      } else {
        if n.len() == 1 { numbering("1.", ..n) }
        else { numbering("1.1", ..n) }
      }
    }
  })

  // Only tweak appendix numbers in the TOC; otherwise keep Typst's default layout.
  show outline.entry: it => {
    if it.element.func() != heading { return it }
    if it.element.numbering == none { return it }
    let loc = it.element.location()
    let txt = content-to-string(it.element.body)
    if not (txt.contains("Appendix") or in-appendix.at(loc)) {
      // Non-appendix entries use the default formatting
      return it
    }

    // For appendix entries, override the number prefix to include "A"
    let n = counter(heading).at(loc)
    let prefix = if it.element.level == 1 {
      "A" + numbering("1", ..n)
    } else {
      "A" + numbering("1.1", ..n)
    }

    link(loc)[#grid(
      columns: (auto, 0.6em, 1fr, auto),
      align: (left, left, right),
      [#prefix],
      [],
      [#it.element.body #box(width: 1fr, it.fill)],
      it.page()
    )]
  }

  // Base Settings
  set page(paper: "a4", margin: 2.5cm, numbering: "1")
  set text(size: 12pt, lang: "en", font: "Libertinus Serif", hyphenate: true)
  set par(justify: true)
  set list(indent: 1em)
  set enum(indent: 1em)
  set cite(style: citation-style)
  set bibliography(style: citation-style, title: none)
  set math.equation(numbering: "(1)")
  show figure.where(kind: table): set figure.caption(position: bottom)
  set figure(gap: 1em, numbering: (..num) => numbering("1.1", counter(heading).get().first(), num.pos().first()))

  show heading.where(level: 2): it => { v(0.8em); it; v(0.4em) }
  show heading.where(level: 3): it => { v(0.6em); it; v(0.2em) }

  let logo = if university-logo != none { university-logo } else { image("curtin-logo.png") }
  let display-author = if type(author) == array { author.join(", ") } else { author }

  // Compact Header Table
  block(width: 100%)[
    #set align(left)
    #table(
      columns: (1fr, 1fr),
      stroke: none,
      inset: (x: 0pt, y: 5pt),
      align: (left + horizon, left + horizon),
      // Row 1: Logo and Unit details
      {
        set image(height: 1.2cm)
        logo
      },
      [*#upper(content-to-string(unit-code))* \ *#content-to-string(unit-name)*],
      // Row 2: Assignment Title
      table.cell(colspan: 2)[#v(0.5em) #text(14pt, weight: "bold")[#title]],
      // Row 3: Student Name
      table.cell(colspan: 2)[#display-author],
      // Row 4: Student ID and Date
      [*Student ID:* #student-id], table.cell(align: right)[*Date:* #parse-date(date).decl]
    )
    #line(length: 100%, stroke: 0.5pt)
  ]

  v(1em)
  set align(left)

  // Reset heading counter so body starts at 1
  counter(heading).update(0)

  body

  if used-ai != none {
    pagebreak(weak: true)
    ai-declaration(used-ai: used-ai)
  }
}
