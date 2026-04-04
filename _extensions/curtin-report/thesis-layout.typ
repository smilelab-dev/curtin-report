#import "utils.typ": *

#let thesis(
  title: [],
  enrolling-area: [],
  orcid: [],
  degree: [],
  date: [],
  declaration-date: [],
  project: [],
  project-type: [],
  author: (),
  student-id: [],
  course: [],
  mat-number: [],
  course-acronym: [],
  start-date: none,
  end-date: none,
  supervisor: [],
  university-supervisor: [],
  company: [],
  company-location: [],
  university: [],
  university-logo: none,
  company-logo: [],
  confidentiality-notice: [],
  place-of-authorship: [],
  path-to-abstract: [],
  citation-style: "ieee",
  font: "Libertinus Serif",
  text-lang: "en",
  outline-style: "default",
  margins: 2.5cm,
  leading-spaces: 1.5em,
  text-size: 12pt,
  par-spacing: 1.2em,
  figure-gap-above: 1em,
  figure-gap-under: 1em,
  table-caption-position: bottom,
  heading-name-as-supplement: false,
  path-to-annex: none,
  used-ai: none,
  human-ethics-approval: none,
  animal-ethics-approval: none,
  body
) = {
  // States
  let in-appendix = state("in-appendix", false)
  let appendix-started = state("appendix-started", false)

  set document(author: author, title: title)

  // Global heading rule: handles unnumbered titles and Level 1 Chapter Styling
  show heading: it => {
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

      context if not _in-outline.get() and not txt.contains("Declaration") { pagebreak(weak: true) }

      // Reset counters for figures per numbered chapter
      if not is-special {
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(figure.where(kind: raw)).update(0)
      }

      set text(size: text-size + 10pt, weight: "bold")
      v(4em)
      if is-special and it.numbering != none {
        heading(it.body, numbering: none, level: 1, outlined: it.outlined)
      } else {
        it
      }
      v(2em)
    } else {
      it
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
  set page(paper: "a4", margin: (left: 4cm, right: 2.5cm, top: 2.5cm, bottom: 2.5cm))
  set text(size: text-size, font: font, lang: text-lang, hyphenate: true)
  set par(justify: true, leading: leading-spaces, spacing: par-spacing)
  set cite(style: citation-style)
  set bibliography(style: citation-style, title: none)
  set math.equation(numbering: "(1)")
  show figure.where(kind: table): set figure.caption(position: table-caption-position)
  set figure(gap: 1em, numbering: (..num) => numbering("1.1", counter(heading).get().first(), num.pos().first()))

  // Heading styling for levels 2 and 3
  show heading.where(level: 2): it => {
    set text(size: text-size + 6pt, weight: "bold")
    v(1.2em); it; v(0.8em)
  }
  show heading.where(level: 3): it => {
    set text(size: text-size + 4pt, weight: "bold")
    v(1em); it; v(0.6em)
  }

  // --- Frontmatter ---

  import "titlepage.typ": *
  titlepage(
    title: title, author: author, enrolling-area: enrolling-area,
    orcid: orcid, degree: degree, date: parse-date(date).title,
    university-logo: if university-logo != none { university-logo } else { image("curtin-logo.png") }
  )

  counter(page).update(0)
  pagebreak(weak: true)

  import "declaration.typ": *
  declaration(
    title: title, author: author, project: project, project-type: project-type,
    place-of-authorship: place-of-authorship,
    date: if declaration-date != [] and declaration-date != none { declaration-date } else { parse-date(date).decl },
    lang: text-lang,
    human-ethics-approval: human-ethics-approval,
    animal-ethics-approval: animal-ethics-approval
  )

  pagebreak(weak: true)
  set page(numbering: "i", number-align: top + right) // Requirement: Lowercase Roman i, ii, iii
  counter(page).update(1)

  // Abstract handling (forced placement in frontmatter)
  if path-to-abstract != [] and path-to-abstract != none {
    heading(level: 1, numbering: none, outlined: true)[Abstract]
    include path-to-abstract
    pagebreak(weak: true)
  }

  // TOC
  _in-outline.update(true)
  outline(title: "Table of Contents", depth: 3)
  _in-outline.update(false)
  pagebreak(weak: true)

  // List of Figures
  _in-outline.update(true)
  heading(level: 1, numbering: none, outlined: true)[List of Figures]
  outline(title: none, target: figure.where(kind: image))
  _in-outline.update(false)
  pagebreak(weak: true)

  // List of Tables
  _in-outline.update(true)
  heading(level: 1, numbering: none, outlined: true)[List of Tables]
  outline(title: none, target: figure.where(kind: table))
  _in-outline.update(false)
  pagebreak(weak: true)

  // --- Body ---

  set page(numbering: "1")
  counter(page).update(1)
  counter(heading).update(0) // Start chapters at 1
  set heading(supplement: (..h) => h.at(0).body) if heading-name-as-supplement

  body

  // --- Backmatter ---

  if used-ai != none {
    pagebreak(weak: true)
    ai-declaration(used-ai: used-ai)
  }

  if path-to-annex != none and path-to-annex != [] {
    include path-to-annex
  }
}
