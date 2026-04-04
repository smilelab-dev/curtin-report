#let content-to-string(it) = {
  if type(it) == str { it }
  else if it == none { "" }
  else if it == [ ] { " " }
  else if it.has("text") { it.text }
  else if it.has("children") { it.children.map(content-to-string).join("") }
  else if it.has("body") { content-to-string(it.body) }
  else { "" }
}

#let parse-date(date-val) = {
  let title-date = date-val
  let decl-date = date-val

  if type(date-val) == str {
    let parts = date-val.split("-")
    if parts.len() == 3 {
      let year = int(parts.at(0))
      let month = int(parts.at(1))
      let day = int(parts.at(2))
      let dt = datetime(year: year, month: month, day: day)
      title-date = dt.display("[month repr:long] [year]")
      decl-date = dt.display("[day] [month repr:long] [year]")
    }
  } else if type(date-val) == datetime {
    title-date = date-val.display("[month repr:long] [year]")
    decl-date = date-val.display("[day] [month repr:long] [year]")
  }

  return (title: title-date, decl: decl-date)
}

#let ai-declaration(used-ai: none) = {
  if used-ai != none {
    heading("Declaration of Use of Artificial Intelligence-based Tools", numbering: none)
    [Artificial intelligence (AI)-based tools were used in this work. Table 1 provides an overview of the tools used and their respective purpose.]

    let parsed = ()
    for row in used-ai {
      if type(row) == array {
        parsed.push(row.at(0))
        parsed.push(row.at(1))
      }
    }

    figure(
      table(
        columns: (1fr, 3fr),
        fill: (_, y) => if y == 0 { luma(75%) } else { none },
        align: left,
        table.header([*Tool*], [*Description of Use*]),
        ..parsed
      ),
      caption: [List of Artificial Intelligence-based Tools used]
    )
  }
}

#let _in-outline = state("in-outline", false)
#let flex-caption(short: none, long: none) = context if _in-outline.get() and (short == none or short == []) { long } else if _in-outline.get() { short } else { long }

#let pa-figure(source, caption: none, ..args) = {
  if type(caption) == content {
    figure(
      source,
      caption: caption,
      ..args
    )
  } else if type(caption) == dictionary {
    figure(
      source,
      caption: flex-caption(long: caption.long, short: caption.short),
      ..args
    )
  } else {
    panic("Something is wrong with your caption type.")
  }
}
