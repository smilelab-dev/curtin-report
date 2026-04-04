#let titlepage(
  title: [],
  author: [],
  enrolling-area: [],
  orcid: [],
  degree: [],
  date: [],
  university-logo: [],
) = {

  set page(
    margin: (top: 2.5cm, right: 2.5cm, bottom: 2.5cm, left: 4cm),
    numbering: none
  )

  set align(center)

  v(1.5cm)

  if university-logo != [] and university-logo != none {
    set image(height: 1.5cm)
    university-logo
    v(1.5cm)
  }

  if enrolling-area != [] {
    text(size: 12pt, weight: "bold")[#enrolling-area]
  }

  v(1.6fr)

  text(size: 14pt, weight: "bold")[#title]

  v(1.2fr)

  if type(author) == array {
    text(size: 12pt, weight: "bold")[#author.join(", ")]
  } else {
    text(size: 12pt, weight: "bold")[#author]
  }

  if orcid != [] {
    v(0.8em)
    text(size: 10pt, weight: "bold")[#orcid]
  } else {
    v(0.8em + 10pt) // Maintain vertical spacing when ORCID is missing
  }

  v(2.25fr)

  block[
    #set par(leading: 0.5em)
    #text(size: 10pt, weight: "bold")[
      This thesis is presented for the Degree of      #degree      of      Curtin University
    ]
  ]

  v(1.4fr)

  text(size: 12pt, weight: "bold")[#date]

  v(1.5cm)
}
