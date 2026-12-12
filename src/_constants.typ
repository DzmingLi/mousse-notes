/// Constant values.
///
/// To change these values, you are recommended to make your own fork of the
/// template.

/// Horizontal size of indentations.
#let INDENT = 1.4em

/// Spacing within paragraphs
#let LEADING = 0.5em + 1pt
/// Spacing between paragraphs
#let SPACING = LEADING

#let FONTS = (
  body: ("New Computer Modern", "SimSun", "Noto Serif CJK SC"),
  heading: ("New Computer Modern", "SimHei", "Noto Sans CJK SC"),
  math: "New Computer Modern Math",
)

/// The `space` element type.
#let space = {
  [
    a
  ]
    .children
    .at(0)
    .func()
}
