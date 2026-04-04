#import "utils.typ": *

#let report(
  title: [],
  subtitle: [],
  author: (),
  group-authors: (),
  student-id: [],
  date: none,
  unit-code: [],
  unit-name: [],
  instructor: [],
  report-label: [],
  university-logo: none,
  include-declaration: false,
  project: [],
  project-type: [],
  declaration-date: [],
  citation-style: "ieee",
  used-ai: none,
  body
) = {
  // Shared States
  let in-appendix = state("in-appendix", false)
  let appendix-started = state("appendix-started", false)

  // Document metadata
  set document(author: author, title: title)

  // Global heading rule: handles unnumbered titles and Level 1 Chapter Styling
  show heading: it => {
    // Recursion guard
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

      context if not _in-outline.get() { pagebreak(weak: true) }

      set text(size: 12pt + 6pt, weight: "bold")
      v(1.5em)
      if is-special and it.numbering != none {
        heading(it.body, numbering: none, level: 1, outlined: it.outlined)
      } else {
        it
      }
      v(1em)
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


  set page(paper: "a4", margin: 2.5cm, numbering: none)
  set text(size: 12pt, lang: "en", font: "Libertinus Serif")
  set cite(style: citation-style)
  set bibliography(style: citation-style, title: none)

  show heading.where(level: 2): it => {
    set text(size: 12pt + 4pt, weight: "bold")
    v(1.2em); it; v(0.8em)
  }
  show heading.where(level: 3): it => {
    set text(size: 12pt + 2pt, weight: "bold")
    v(1em); it; v(0.6em)
  }

  let logo = if university-logo != none { university-logo } else { image("curtin-logo.png") }

  // Title Page
  {
    set align(center)
    if logo != none {
      set image(height: 1.5cm, fit: "contain"); logo
    }
    v(2.5em)
    if unit-code != [] { text(14pt, weight: "bold")[#upper(content-to-string(unit-code))]; v(0.5em) }
    if unit-name != [] { text(14pt, weight: "bold")[#upper(content-to-string(unit-name))]; v(3em) }
    if report-label != [] { text(14pt, weight: "bold")[#upper(content-to-string(report-label))]; v(1.2em) }
    text(14pt, weight: "bold")[#title]
    if subtitle != [] { v(0.8em); text(14pt, weight: "bold")[#subtitle] }
    v(5fr)
    [*SUBMITTED BY*]
    v(0.5em)

    if group-authors != () and group-authors != none and group-authors.len() > 1 {
      let processed = ()
      let has_role = false
      let has_pc = false
      for row in group-authors {
        let r = if type(row) == array { row } else { (row,) }
        let name = if r.len() > 0 { r.at(0) } else { [] }
        let id = if r.len() > 1 { r.at(1) } else { [] }
        let role = if r.len() > 2 and r.at(2) != none and r.at(2) != "" { r.at(2) } else { [] }
        let pc = if r.len() > 3 and r.at(3) != none and r.at(3) != "" { r.at(3) } else { [] }
        if role != [] { has_role = true }
        if pc != [] { has_pc = true }
        processed.push((name, id, role, pc))
      }
      let headers = ([*Name*], [*Student ID*])
      if has_role { headers.push([*Role*]) }
      if has_pc { headers.push([*Contribution*]) }
      let cols = if headers.len() <= 2 { (auto, auto) } else if headers.len() == 3 { (1fr, 0.8fr, 1.5fr) } else { (1fr, 0.8fr, 2fr, 0.8fr) }
      align(center)[#block(width: if headers.len() <= 2 { auto } else { 100% })[
        #table(columns: cols, stroke: none, align: left, inset: (x: 0.5em, y: 0.4em), table.header(..headers),
          ..processed.map(r => {
            let row_out = (r.at(0), r.at(1))
            if has_role { row_out.push(r.at(2)) }
            if has_pc { row_out.push(r.at(3)) }
            row_out
          }).flatten()
        )
      ]]
    } else {
      let display-author = if type(author) == array { author.join(", ") } else { author }
      let display-id = student-id
      if (display-id == [] or display-id == "" or display-id == none) and type(group-authors) == array and group-authors.len() == 1 {
        display-author = group-authors.at(0).at(0); display-id = group-authors.at(0).at(1)
      }
      [#display-author \ Student ID: #display-id]
    }
    v(5fr)
    if instructor != [] { [*INSTRUCTOR:* #instructor]; v(5fr) }
    [*SUBMISSION DATE:* #parse-date(date).decl]
    v(2cm)
  }

  pagebreak()
  if include-declaration {
    import "declaration.typ": *
    declaration(title: title, author: author, project: project, project-type: if project-type != [] { project-type } else { "report" }, date: if declaration-date != [] and declaration-date != none { declaration-date } else { parse-date(date).decl }, lang: "en")
    pagebreak()
  }

  set page(margin: 2.5cm, numbering: "I") // Requirement: Roman for TOC
  counter(page).update(1)

  _in-outline.update(true)
  outline(title: "Table of Contents", depth: 3)
  _in-outline.update(false)

  pagebreak()

  // Reset counters for body
  set page(numbering: "1")
  counter(page).update(1)
  counter(heading).update(0)

  set align(left)
  set par(justify: true, spacing: 1.2em)
  body
  if used-ai != none { pagebreak(weak: true); ai-declaration(used-ai: used-ai) }
}
