#import "constants.typ": FONTS, LEADING

/// Math element style
#let math-style(body) = {
  show math.equation: it => {
    set text(font: FONTS.math)
    it
  }

  show math.equation.where(block: true): it => {
    set block(breakable: true, above: 11pt, below: 11pt)
    it
  }

  set math.equation(numbering: "(1)")
  // only number labelled equations
  show math.equation: it => {
    // https://forum.typst.app/t/how-to-conditionally-enable-equation-numbering-for-labeled-equations/977
    if it.block and not it.has("label") [
      #counter(math.equation).update(v => v - 1)
      #math.equation(it.body, block: true, numbering: none)#label("__dz_notes_unnumbered_equation")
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

/// Figures style
#let figure-style(body) = {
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

// Keep top-level figures together with the paragraph flow. Apply this before
// other show rules wrap the document body in styled elements.
#let figure-flow(body) = {
  if not body.has("children") {
    return body
  }

  for item in body.children {
    if item.func() == figure {
      v(LEADING / 4, weak: true)
      box(width: 100%, item)
      linebreak()
    } else {
      item
    }
  }
}
