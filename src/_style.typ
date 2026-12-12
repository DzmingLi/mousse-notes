/// Styles for paged documents

#import "_constants.typ": *
#import "@preview/cuti:0.4.0": show-cn-fakebold

/// Math element style
#let _style-math(body) = {
  show math.equation: it => {
    set text(font: FONTS.math)
    it
  }

  show math.equation.where(block: true): it => {
    set block(breakable: true, above: 11pt, below: 11pt)
    it
  }

  show math.qed: "▮"

  set math.equation(numbering: "(1)")
  // only number labelled equations
  show math.equation: it => {
    // https://forum.typst.app/t/how-to-conditionally-enable-equation-numbering-for-labeled-equations/977
    if it.block and not it.has("label") [
      #counter(math.equation).update(v => v - 1)
      #math.equation(it.body, block: true, numbering: none)#label("__mousse_NOLABEL")
    ] else {
      it
    }
  }

  // show equation references as simply (1)
  show ref: it => {
    if (
      it.has("element") and it.element != none and it.element.func() == math.equation and it.element.numbering != none
    ) {
      link(
        it.element.location(),
        numbering(
          it.element.numbering,
          ..counter(math.equation).at(it.element.location()),
        ),
      )
    } else {
      it
    }
  }

  body
}

/// Paragraph & body text style
#let _style-body(body) = context {
  let chinese = text.lang == "zh"
  let body-leading = 2.6pt
  set text(font: FONTS.body, top-edge: 0.8em, bottom-edge: -0.2em)
  set par(
    first-line-indent: (amount: if chinese { 2em } else { INDENT }, all: chinese),
    justify: true,
    spacing: body-leading,
    leading: body-leading,
  )

  // Lists
  set terms(hanging-indent: INDENT)
  set enum(indent: INDENT / 2, numbering: "1.")
  set list(indent: INDENT)

  // make non-tight spacing work (since SPACING == LEADING)
  let non-tight-style = it => {
    set par(spacing: LEADING * 2)
    v(LEADING * 2, weak: true)
    it
    v(LEADING * 2, weak: true)
  }

  show enum.where(tight: false): non-tight-style
  show list.where(tight: false): non-tight-style
  show terms.where(tight: false): non-tight-style

  let f(it) = {
    // no nested indents
    set terms(indent: 0em)
    set enum(indent: 0em)
    set list(indent: 0em)

    set block(breakable: true)
    v(weak: true, LEADING)
    it
    v(weak: true, LEADING)
  }

  show list: f
  show enum: f
  show terms: f

  body
}

/// Code block / raw text style
#let _style-code(body) = {
  show raw: set block(
    fill: rgb("#f7f7f7"),
    inset: (left: 1em, top: 1em, bottom: 1em),
    above: 1em,
    below: 1em,
    width: 100%,
  )
  show raw.where(block: true): set text(size: 0.8em)
  set raw(theme: "_grayscale.tmTheme")
  body
}

/// Section heading style
#let _style-heading(body) = {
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

/// Hyperlink and internal reference style
#let _style-link(body) = {
  show link: it => {
    if type(it.dest) != str {
      // local link
      it
    } else if (it.body == [#it.dest]) {
      // URL (no custom text)
      set text(fill: blue)
      set text(font: "DejaVu Sans Mono", size: 0.8em)
      box(it)
    } else {
      // URL (custom text)
      set text(fill: blue)
      show text: underline
      box(it)
    }
  }

  body
}

#let _header = context {
  let location = here()
  let physical-page = location.page()
  let cover = query(<__mousse_title_page>).first(default: none)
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

#let _style-running-header(body) = {
  set page(
    margin: (bottom: 7%),
    header: _header,
    header-ascent: 22pt,
    footer: none,
  )
  body
}

/// Check if an element is a theorem environment.
#let _is-thm-block(it) = {
  return (
    it != none
      and it.has("body")
      and it.body.has("children")
      and it.body.children.len() > 0
      and it.body.children.first().func() == metadata
      and it.body.children.first().value == "__mousse_thmenv"
  )
}

/// Figures style
#let _style-figures(body) = {
  show figure: it => {
    v(LEADING * 2)
    it
    v(LEADING * 2)
  }

  show figure.caption: it => context {
    set text(size: 0.9em)
    smallcaps[#it.supplement #it.counter.display()#it.separator]
    it.body
  }

  show figure.where(kind: table): it => {
    set table.hline(stroke: 0.5pt)
    set table(
      align: left,
      stroke: (_, y) => (
        top: if y <= 1 { 1pt } else { 0pt },
        bottom: 1pt,
      ),
    )
    show table.cell.where(y: 0): it => {
      show text: emph
      it
    }
    set figure.caption(position: top)
    set figure(gap: 1em)
    it
  }

  body
}

/// Handle references to theorem environments.
///
/// Implementation trick from typst-marginalia v0.3.0.
/// https://github.com/nleanba/typst-marginalia/blob/382e640c38e7229d4303ba09c773b5d04a898f03/lib.typ
///
/// Details:
/// - Theorems are identified with a special `metadata()` tag at the beginning.
/// - Theorems know their index by counting how many theorems were before them.
/// - This index is used to uniquely label the `figure()` within the theorem.
/// - The labelling step is within an opaque `context` block. To expose the
///   label to outsiders, we use a `metadata` element.
/// - Whenever a `ref()` occurs, and its target contains the special metadata
///   tag, intercept the reference, and make it point to the `figure()` instead
///   of the `#theorem[]` sequence.
#let _style-ref(body) = {
  show ref: it => context {
    let target = it.element
    if (_is-thm-block(target)) {
      let dest-meta = query(selector(<__mousse_thm_figure_meta>).after(target.location())).at(0)
      ref(dest-meta.value.label)
    } else {
      it
    }
  }

  body
}

// Handle spacing between blocks.
//
// Works around https://github.com/typst/typst/issues/3206.
// Also sets spacing around theorem environments.
//
// Must be the last show rule, because we can't recurse into `styled()` elements
#let _block-spacing(rest) = {
  if not rest.has("children") {
    return rest
  }

  for (idx, it) in rest.children.enumerate() {
    let is-figure = it.func() == figure
    let is-space = it.func() == space
    let is-thm-environment = _is-thm-block(it)

    // scan the next elements
    let next-element = none
    let before-parbreak = false
    for i in (1, 2, 3) {
      let next = rest.children.at(idx + i, default: none)
      if next == none {
        break
      }
      if next.func() == parbreak {
        before-parbreak = true
      }
      if (
        (next != none) and not (next.func() == space) and not (next.func() == parbreak)
      ) {
        next-element = next
        break
      }
    }

    let zero-width-space = "​"

    if is-figure {
      // Separate the figure from the prior paragraph without breaking it.
      v(LEADING / 4, weak: true)
      // prevent math block from breaking the paragraph
      box(width: 100%, it)
      linebreak()
    } else if is-thm-environment {
      // theorems can not be boxed because that prevents breaking across pages.
      // treat them specially here.

      v(SPACING * 2.5, weak: true)
      it
      // insert spacing if the next thing isn't another theorem
      if next-element != none and not _is-thm-block(next-element) {
        v(SPACING * 2.5, weak: true)

        // indent the next paragraph after a theorem if there is a paragraph break.
        // (work around typst issue 3206.)
        if before-parbreak {
          context {
            // insert an invisible character
            zero-width-space
            // cancel its height and the paragraph spacing height
            v(-(measure(zero-width-space).height + SPACING))
          }
        }
      }
    } else {
      it
    }
  }
}

/// Main style entry point
#let style(body) = {
  show: _style-body
  show: show-cn-fakebold
  show: _style-heading
  show: _style-code
  show: _style-figures
  show: _style-running-header
  show: _style-link
  show: _style-math

  // Update counters on new chapter
  show heading.where(level: 1): it => {
    counter(footnote).update(0)
    counter("__moussethm-thmlike").update(0)
    counter("__moussethm-example").update(0)
    it
  }

  // DO NOT TOUCH ANYTHING BELOW (cursed workarounds)

  show: _style-ref
  // this needs to be the very last show rule
  show: _block-spacing

  body
}
