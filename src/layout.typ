#import "constants.typ": FONTS, LEADING

/// Section heading style
#let heading-style(body) = {
  // Match the hierarchy of 11 pt lecture notes, with upright numbering.
  let heading-func = (size, above, below, it) => {
    set text(size: size)
    set par(first-line-indent: 0pt, justify: false)
    block(
      sticky: true,
      above: above,
      below: below,
      {
        if it.numbering != none and it.outlined {context {
          counter(heading).display(it.numbering)
          h(1em)
        }}
        it.body
      },
    )
  }

  show heading.where(level: 1): set heading(supplement: "Chapter")
  // Chapter
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    set align(center)
    set par(first-line-indent: 0.0em, justify: false)
    set text(hyphenate: false)
    block(
      width: 100%,
      height: auto,
      {
        set text(size: 17.28pt)
        (emph(it.body))
      }
        + if it.outlined {
          emph[
            #v(0.9em, weak: true)
            #if it.numbering != none and it.outlined {context [
              #set text(size: 12pt)
              #smallcaps[Chapter] #counter(heading).display(it.numbering)
            ]}
          ]
        },
    )
    v(LEADING * 4, weak: true)
  }

  // Section
  show heading.where(level: 2): it => heading-func(14.4pt, 18pt, 12pt, it)

  // Sub-section
  show heading.where(level: 3): it => heading-func(12pt, 17pt, 8pt, it)

  // Styles for all headings
  show heading: it => {
    // Chapter openings retain the stock text metrics rather than the body grid.
    set text(top-edge: "cap-height", bottom-edge: "baseline") if it.level == 1
    set text(
      font: FONTS.heading,
      hyphenate: false,
      weight: "regular",
    )
    if it.level >= 4 { heading-func(11pt, 17pt, 8pt, it) } else { it }
  }
  set heading(numbering: "1.1")

  body
}

#let _header = context {
  let location = here()
  let physical-page = location.page()
  let cover = query(<__dz_notes_cover>).first(default: none)
  if cover != none and cover.location().page() == physical-page {
    return
  }

  let chapters = selector(heading.where(level: 1))
  let upcoming = query(chapters.after(location)).first(default: none)
  let chapter = if upcoming != none and upcoming.location().page() == physical-page {
    upcoming
  } else {
    query(chapters.before(location)).last(default: none)
  }

  set text(font: FONTS.body, size: 11pt, weight: "regular")
  let title = if chapter != none { text(font: FONTS.heading, chapter.body) } else { [] }
  let number = counter(page).display()
  let even = calc.even(physical-page)
  let columns = if even { (auto, 1fr) } else { (1fr, auto) }
  let cells = if even { (number, title) } else { (title, number) }
  place(bottom, stack(
    spacing: 2pt,
    grid(columns: columns, column-gutter: 1em, align: (left, right), ..cells),
    line(length: 100%, stroke: 0.4pt),
  ))
}

#let page-style(body) = {
  set page(
    margin: (bottom: 7%),
    header: _header,
    header-ascent: 22pt,
    footer: none,
  )
  body
}
