#import "curtin-report.typ": *

#let doc-type = "$if(doc-type)$$doc-type$$else$thesis$endif$"
#show: doc => {
  if doc-type == "assignment" {
    assignment(
$if(title)$
      title: [$title$],
$endif$
$if(unit-code)$
      unit-code: [$unit-code$],
$endif$
$if(unit-name)$
      unit-name: [$unit-name$],
$endif$
$if(by-author)$
      author: ($for(by-author)$"$it.name.literal$"$sep$, $endfor$,),
$elseif(author)$
      author: ("$author$",),
$endif$
      student-id: $if(first-author-id)$"$first-author-id$"$else$none$endif$,
$if(date)$
      date: "$date$",
$endif$
$if(citation-style)$
      citation-style: "$citation-style$",
$elseif(bib-style)$
      citation-style: "$bib-style$",
$endif$
$if(university-logo)$
      university-logo: image("$university-logo$"),
$endif$
      used-ai: $if(used-ai)$(
$for(used-ai)$
        ($for(it)$"$it$"$sep$, $endfor$),
$endfor$
      )$else$none$endif$,
      doc
    )
  } else if doc-type == "report" {
    report(
$if(title)$
      title: [$title$],
$endif$
$if(subtitle)$
      subtitle: [$subtitle$],
$endif$
$if(unit-code)$
      unit-code: [$unit-code$],
$endif$
$if(unit-name)$
      unit-name: [$unit-name$],
$endif$
$if(instructor)$
      instructor: [$instructor$],
$endif$
$if(report-label)$
      report-label: [$report-label$],
$endif$
$if(include-declaration)$
      include-declaration: $include-declaration$,
$endif$
$if(project)$
      project: [$project$],
$endif$
$if(project-type)$
      project-type: [$project-type$],
$endif$
$if(declaration-date)$
      declaration-date: "$declaration-date$",
$endif$
      group-authors: $if(by-author)$(
$for(by-author)$
        (
          "$it.name.literal$",
          $if(it.id)$"$it.id$"$else$none$endif$,
          $if(it.orcid)$"$it.orcid$"$else$none$endif$,
          $if(it.email)$"$it.email$"$else$none$endif$
        ),
$endfor$
      )$else$none$endif$,
$if(by-author)$
      author: ($for(by-author)$"$it.name.literal$"$sep$, $endfor$,),
$elseif(author)$
      author: ("$author$",),
$endif$
      student-id: $if(first-author-id)$"$first-author-id$"$else$none$endif$,
$if(date)$
      date: "$date$",
$endif$
$if(citation-style)$
      citation-style: "$citation-style$",
$elseif(bib-style)$
      citation-style: "$bib-style$",
$endif$
$if(university-logo)$
      university-logo: image("$university-logo$"),
$endif$
      used-ai: $if(used-ai)$(
$for(used-ai)$
        ($for(it)$"$it$"$sep$, $endfor$),
$endfor$
      )$else$none$endif$,
      doc
    )
  } else {
    thesis(
$if(title)$
      title: [$title$],
$endif$
$if(enrolling-area)$
      enrolling-area: [$enrolling-area$],
$endif$
$if(orcid)$
      orcid: [$orcid$],
$endif$
$if(degree)$
      degree: [$degree$],
$endif$
$if(date)$
      date: "$date$",
$endif$
$if(declaration-date)$
      declaration-date: "$declaration-date$",
$endif$
$if(project)$
      project: [$project$],
$endif$
      project-type: $if(project-type)$[$project-type$]$else$doc-type$endif$,
$if(by-author)$
      author: ($for(by-author)$"$it.name.literal$"$sep$, $endfor$,),
$elseif(author)$
      author: ("$author$",),
$endif$
      student-id: $if(first-author-id)$"$first-author-id$"$else$none$endif$,
$if(course)$
      course: [$course$],
$endif$
$if(mat-number)$
      mat-number: [$mat-number$],
$endif$
$if(course-acronym)$
      course-acronym: [$course-acronym$],
$endif$
$if(start-date)$
      start-date: [$start-date$],
$endif$
$if(end-date)$
      end-date: [$end-date$],
$endif$
$if(supervisor)$
      supervisor: [$supervisor$],
$endif$
$if(university-supervisor)$
      university-supervisor: [$university-supervisor$],
$endif$
$if(company)$
      company: [$company$],
$endif$
$if(company-location)$
      company-location: [$company-location$],
$endif$
$if(university)$
      university: [$university$],
$endif$
$if(university-logo)$
      university-logo: image("$university-logo$"),
$endif$
$if(company-logo)$
      company-logo: image("$company-logo$"),
$endif$
$if(confidentiality-notice)$
      confidentiality-notice: [$confidentiality-notice$],
$endif$
$if(place-of-authorship)$
      place-of-authorship: [$place-of-authorship$],
$endif$
$if(human-ethics-approval)$
      human-ethics-approval: [$human-ethics-approval$],
$endif$
$if(animal-ethics-approval)$
      animal-ethics-approval: [$animal-ethics-approval$],
$endif$
$if(path-to-abstract)$
      path-to-abstract: "$path-to-abstract$",
$endif$
$if(path-to-annex)$
      path-to-annex: "$path-to-annex$",
$endif$
$if(citation-style)$
      citation-style: "$citation-style$",
$elseif(bib-style)$
      citation-style: "$bib-style$",
$endif$
$if(outline-style)$
      outline-style: "$outline-style$",
$endif$
$if(lang)$
      text-lang: "$lang$",
$endif$
$if(mainfont)$
      font: "$mainfont$",
$endif$
$if(fontsize)$
      text-size: $fontsize$,
$endif$
      used-ai: $if(used-ai)$(
$for(used-ai)$
        ($for(it)$"$it$"$sep$, $endfor$),
$endfor$
      )$else$none$endif$,
      doc,
    )
  }
}
