// Course organization: lessons, project delivery and exam.
// Dates must be updated every academic year.
#import "theme.typ": *

#show: presentation.with(title: "Course organization")

#cover(
  kicker: [Lab],
  title: [Course organization],
  subtitle: [Lessons, project delivery and exam],
)

// --------------------------------------------------------------------- Lab

#let big-card(title, body) = block(
  width: 100%,
  inset: 18pt,
  radius: 6pt,
  fill: colors.panel,
  {
    text(size: 15pt, weight: "semibold", fill: colors.muted, upper(title))
    v(0.5em)
    set text(size: 20pt)
    body
  },
)

#slide[The lab consists of eight lessons and an individual project][
  #grid(
    columns: (1fr, 1fr, 1fr),
    column-gutter: 18pt,
    big-card[Lessons][Eight two-hour lessons.],
    big-card[Project][Individual, about 15 hours of work. The assignment is described in the project specification.],
    big-card[Exam][Written exam and project evaluation. The written exam carries more weight in the final grade.],
  )
]

// ---------------------------------------------------------------- Delivery

#let milestone(day, caption, highlighted: false) = align(center, {
  box(
    inset: (x: 14pt, y: 10pt),
    radius: 5pt,
    fill: if highlighted { colors.highlight } else { colors.panel },
    stroke: if highlighted { 1.5pt + colors.highlight-rule } else { none },
    text(size: 20pt, weight: "semibold", day),
  )
  v(0.4em)
  text(size: 16pt, fill: colors.muted, caption)
})

#slide[The project must be delivered in every session in which you take the written exam][
  #grid(
    columns: (1fr, auto, 1fr, auto, 1fr),
    align: horizon,
    milestone([16 Jan 2027], [delivery deadline,\ 23:59], highlighted: true),
    text(size: 26pt, fill: colors.faint, sym.arrow.r),
    milestone([18 Jan 2027], [first exam]),
    text(size: 26pt, fill: colors.faint, sym.arrow.r),
    milestone([...], [second exam,\ same delivery]),
  )
  #v(0.8em)
  #set text(size: 18pt)
  - Sessions: winter (two exams), summer (two exams) and September (one exam).
  - The deadline is 23:59 two days before the first exam of the session, and applies to the whole session.
  - Only one delivery per session is allowed. Without a delivery you cannot take the written exam in that session.
]

// -------------------------------------------------------------------- Exam

#let outcome(body, positive: none) = text(
  size: 16pt,
  weight: "semibold",
  fill: if positive == true { colors.actor } else if positive == false { colors.unipd } else { colors.muted },
  body,
)

#slide[The project is evaluated only if the written exam is passed][
  #set text(size: 15pt)
  #table(
    columns: (auto, auto, auto, auto, 1fr),
    stroke: (x, y) => if y == 0 { (bottom: 1.5pt + colors.ink) } else { (bottom: 0.75pt + colors.rule) },
    inset: (x: 11pt, y: 8pt),
    align: left + horizon,
    table.header(
      [*Written exam*], [*Project question*], [*Project*], [*Interview*], [*Outcome*],
    ),
    outcome(positive: false)[< 18], [—], [not evaluated], [—], [The written exam must be retaken. In a later session the project must be delivered again.],
    outcome(positive: true)[≥ 18], outcome(positive: true)[positive], outcome(positive: true)[pass], [—], [Exam passed.],
    outcome(positive: true)[≥ 18], outcome(positive: false)[negative], outcome(positive: true)[pass], outcome(positive: true)[positive], [Exam passed.],
    outcome(positive: true)[≥ 18], outcome(positive: false)[negative], outcome(positive: true)[pass], outcome(positive: false)[negative], [The written exam grade is cancelled. Both delivery and written exam must be repeated.],
    outcome(positive: true)[≥ 18], [any], outcome(positive: false)[fail], [—], [The written exam grade stays valid until the September session. A new project must be delivered.],
  )
  #v(0.2em)
  #note[The project question usually asks for the names of some classes or files of your project, and does not count towards the written exam grade. The interview takes place on Zoom. The written exam carries most of the weight in the final grade.]
]

#let list-card(title, ..items) = block(
  width: 100%,
  inset: 18pt,
  radius: 6pt,
  stroke: (left: 4pt + colors.faint),
  fill: colors.panel,
  {
    text(size: 18pt, weight: "semibold", title)
    v(0.3em)
    set text(size: 17pt)
    list(..items)
  },
)

#slide[Grades are recorded through two separate Uniweb lists][
  #side-by-side(
    alignment: top,
    list-card([Written exam list],
      [required to take the written exam],
      [records the written exam grade],
    ),
    list-card([Final grade list],
      [records the final grade, combining written exam and project],
      [requires a written exam grade of at least 18, a passed project and a positive project question or interview],
    ),
  )
  #v(0.5em)
  #note[The lists close at least five days before the exam, and late registrations are not accepted. Projects are usually evaluated within 15 days of the written exam, and the written feedback is sent through Moodle.]
]

// ------------------------------------------------------------ Installation

#slide[Installing Godot][
  #set text(size: 19pt)
  #set enum(spacing: 0.9em)
  + Download Godot *4.7.2, standard version* (not .NET) from #link("https://godotengine.org")[godotengine.org].
  + Extract the archive and run the executable. No installation is required.
  + Check that the project manager opens.
  #v(0.4em)
  #note[Report any installation problem to the teacher.]
]
