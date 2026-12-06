// Design system for the slides of the Object-Oriented Programming lab.
//
// Principles:
// - the University red marks the structure (cover, titles), never the
//   content, so that it does not mix with the role colours;
// - every slide has an assertion title (a sentence stating the concept) and a
//   body that provides the evidence: code, diagram, comparison;
// - colour has a fixed meaning throughout the course: one colour per role
//   (state, machine, actor), the same in code, diagrams and text;
// - code always comes from the project files, never copied by hand.
//
// Build: from the slides folder,
//   typst compile --root .. --font-path fonts --ignore-system-fonts file.typ

#import "@preview/fletcher:0.5.8" as fletcher: diagram, node, edge

// ---------------------------------------------------------------- Colours ----

#let colors = (
  ink: rgb("#1F2328"),
  muted: rgb("#57606A"),
  faint: rgb("#A0A6AD"),
  panel: rgb("#F5F3EF"),
  rule: rgb("#D9D5CD"),
  highlight: rgb("#FFEDB3"),
  highlight-rule: rgb("#D99A00"),
  // Red of the University of Padua visual identity (Pantone 1807): used only
  // for structural elements, never to carry meaning.
  unipd: rgb("#9B0014"),
  // Roles (Okabe-Ito palette, darkened for contrast on a light background).
  state: rgb("#0A62A8"),
  machine: rgb("#8E3B78"),
  actor: rgb("#007A5E"),
)

// Role variants for the dark panels that imitate the Godot editor.
#let editor-colors = (
  background: rgb("#232830"),
  field: rgb("#1A1E24"),
  text: rgb("#E0E0E0"),
  label: rgb("#AEB4BD"),
  selection: rgb("#3D4F6B"),
  state: rgb("#6CB4F0"),
  machine: rgb("#E39AD3"),
  actor: rgb("#4FD1A8"),
)

#let tint(color) = color.lighten(90%)

#let sans = "Inter"
#let display = "Inter Display"
#let mono = "JetBrains Mono NL"

// Role colour of a class, following the same rules as the syntax
// highlighting (syntax/gdscript.sublime-syntax).
#let role(name) = {
  if name == "StateMachine" { colors.machine }
  else if name.ends-with("State") { colors.state }
  else if name == "Robot" or name == "EnumRobot" { colors.actor }
  else { colors.ink }
}

// Class name in running text, in the colour of its role.
#let cls(name) = text(font: mono, weight: "bold", size: 0.92em, fill: role(name), name)

// -------------------------------------------------------------- Structure ----

// Author of the slides, shown on every cover.
#let author = (name: "Marco Zanella", email: "marco.zanella@unipd.it")

#let presentation(number: none, title: none, body) = {
  set document(title: title, author: author.name)
  set page(
    width: 13.333in,
    height: 7.5in,
    margin: (x: 0.75in, top: 0.6in, bottom: 0.65in),
    footer: context {
      if counter(page).get().first() > 1 {
        set text(size: 11pt, fill: colors.faint)
        grid(columns: (1fr, auto), if number == none [#title] else [Lesson #number · #title], counter(page).display())
      }
    },
  )
  set text(font: sans, size: 22pt, fill: colors.ink, lang: "en")
  set par(leading: 0.65em, justify: false)
  set raw(syntaxes: "syntax/gdscript.sublime-syntax", theme: "syntax/code.tmTheme", tab-size: 4)
  show raw: set text(font: mono)
  show raw.where(block: false): set text(size: 0.9em)
  set list(marker: text(fill: colors.faint, sym.bullet), spacing: 0.9em)
  body
}

// In titles, keywords keep the title font.
#let _title(body, size, weight) = {
  show raw: it => text(font: display, size: size, weight: weight, it.text)
  text(font: display, size: size, weight: weight, body)
}

// Slide with an assertion title; the body fills the remaining space and is
// centred vertically.
#let slide(title, body) = {
  pagebreak(weak: true)
  block(height: 100%, width: 100%, grid(
    rows: (auto, 1fr),
    row-gutter: 0.35in,
    block(width: 92%, below: 0pt, {
      box(width: 0.45in, height: 4pt, fill: colors.unipd)
      v(0.25in, weak: true)
      _title(title, 30pt, "semibold")
    }),
    align(horizon, body),
  ))
}

#let cover(number: none, kicker: auto, title: none, subtitle: none) = {
  pagebreak(weak: true)
  page(fill: colors.unipd, footer: none, {
    set text(fill: white)
    align(horizon, block(width: 80%, {
      text(size: 16pt, weight: "medium", tracking: 0.06em, upper(if kicker == auto [Lesson #number] else { kicker }))
      v(0.3em)
      _title(title, 46pt, "bold")
      if subtitle != none {
        v(0.5em)
        text(size: 20pt, fill: white.transparentize(20%), subtitle)
      }
      v(1.2em)
      text(size: 18pt, weight: "medium", author.name)
      h(0.6em)
      text(size: 16pt, fill: white.transparentize(20%), link("mailto:" + author.email, author.email))
    }))
    place(bottom + left, text(size: 14pt, fill: white.transparentize(25%))[Object-Oriented Programming · Lab · University of Padua])
  })
}

// Slide that opens a part of the lesson.
#let section(title, subtitle: none) = {
  pagebreak(weak: true)
  align(horizon, block(width: 85%, {
    box(width: 0.9in, height: 6pt, fill: colors.unipd)
    v(0.3in, weak: true)
    _title(title, 40pt, "bold")
    if subtitle != none {
      v(0.4em)
      text(size: 20pt, fill: colors.muted, subtitle)
    }
  }))
}

#let side-by-side(ratios: (1fr, 1fr), alignment: horizon, ..cells) = grid(
  columns: ratios,
  column-gutter: 0.5in,
  align: alignment,
  ..cells,
)

// Secondary text below the evidence, for example a caption.
#let note(body) = text(size: 17pt, fill: colors.muted, body)

// ------------------------------------------------------------------- Code ----

// Extracts the given parts from a file: each part is the first line, after the
// previous part, that contains the given string, plus the rest of its block (the whole body for a
// func, otherwise the following non-empty lines). Documentation comments (##)
// are left out.
#let excerpt(path, parts: none, docs: false) = {
  let lines = read(path).replace("\t", "    ").split("\n")
  let chosen = ()
  if parts == none {
    chosen = lines
  } else {
    // Each part is searched after the previous one.
    let start = 0
    for (k, part) in parts.enumerate() {
      let found = lines.slice(start).position(l => l.contains(part))
      assert(found != none, message: "excerpt: «" + part + "» not found in " + path)
      let i = start + found
      let j = i + 1
      if lines.at(i).contains("func ") {
        while j < lines.len() and (lines.at(j).trim() == "" or lines.at(j).starts-with(" ")) { j += 1 }
      } else {
        while j < lines.len() and lines.at(j).trim() != "" { j += 1 }
      }
      start = j
      let block = lines.slice(i, j)
      while block.len() > 0 and block.last().trim() == "" { block = block.slice(0, -1) }
      if k > 0 { chosen.push("") }
      chosen += block
    }
  }
  if not docs {
    chosen = chosen.filter(l => not l.trim().starts-with("##"))
  }
  while chosen.len() > 0 and chosen.last().trim() == "" { chosen = chosen.slice(0, -1) }
  chosen.join("\n")
}

// Code block taken from a file. Lines containing one of the strings in
// `highlight` are highlighted; with `dim: true` the other lines fade into the
// background.
#let code(path, parts: none, highlight: (), dim: false, size: 17pt, label: auto, lang: "gdscript") = {
  let source = excerpt(path, parts: parts)
  let highlighted = source
    .split("\n")
    .enumerate()
    .filter(((n, line)) => highlight.any(h => line.contains(h)))
    .map(((n, line)) => n + 1)
  let name = if label == auto { path.split("/").last() } else { label }
  block(width: 100%, fill: colors.panel, radius: 6pt, inset: (x: 18pt, top: 12pt, bottom: 16pt), {
    if name != none {
      block(below: 12pt, text(font: mono, size: 12pt, fill: colors.muted, name))
    }
    set text(size: size)
    set par(leading: 0.6em)
    show raw.line: it => {
      if it.number in highlighted {
        box(
          width: 100%,
          fill: colors.highlight,
          stroke: (left: 3pt + colors.highlight-rule),
          outset: (left: 18pt, right: 18pt, y: 0.3em),
          it,
        )
      } else if dim and highlighted.len() > 0 {
        text(fill: colors.faint, it.text)
      } else {
        it
      }
    }
    raw(source, lang: lang, block: true)
  })
}

// --------------------------------------------------------------- Diagrams ----

#let graph = diagram.with(
  spacing: (2.2em, 1.6em),
  node-stroke: 1.5pt,
  edge-stroke: 1.3pt + colors.ink,
  mark-scale: 90%,
)

// State diagrams.
#let state(pos, name, ..args) = node(
  pos,
  text(weight: "semibold", name),
  shape: rect,
  corner-radius: 12pt,
  inset: 14pt,
  fill: tint(colors.state),
  stroke: 1.5pt + colors.state,
  ..args,
)
#let initial(pos, ..args) = node(pos, none, shape: circle, radius: 7pt, fill: colors.ink, stroke: none, ..args)
#let transition(..args) = edge(..args, "-|>")
#let event(body) = text(size: 15pt, fill: colors.muted, body)
#let reference(name) = text(font: mono, size: 14pt, fill: colors.state, name)

// UML class diagrams: a class, with its members as strings. Abstract members
// are marked with the prefix "*".
#let uml-class(pos, name, members: (), abstract: false, color: auto, ..args) = {
  let c = if color == auto { role(name) } else { color }
  let header = {
    if abstract { text(size: 11pt, fill: colors.muted)[«abstract»]; linebreak() }
    text(font: mono, size: 15pt, weight: "bold", fill: c, style: if abstract { "italic" } else { "normal" }, name)
  }
  let rows = members.map(m => {
    if m.starts-with("*") { text(style: "italic", m.slice(1)) } else { m }
  })
  node(pos, inset: 0pt, stroke: none, shape: rect, ..args, grid(
    columns: 1,
    stroke: 1.5pt + c,
    fill: (_, y) => if y == 0 { tint(c) } else { white },
    inset: (x: 12pt, y: 8pt),
    align(center, header),
    ..if rows.len() > 0 {
      (align(left, text(font: mono, size: 12.5pt, rows.join(linebreak()))),)
    },
  ))
}
#let inherits(..args) = edge(..args, "-|>", stroke: 1.3pt + colors.ink)
#let associates(..args) = edge(..args, "->", stroke: 1.3pt + colors.ink)
// Composition (filled diamond) and aggregation (hollow diamond): the diamond
// is on the side of the whole, the first node of the edge.
#let composes(..args) = edge(..args, marks: ((inherit: "<>", fill: colors.ink, scale: 220%), none), stroke: 1.3pt + colors.ink)
#let aggregates(..args) = edge(..args, marks: ((inherit: "<>", fill: white, scale: 220%), none), stroke: 1.3pt + colors.ink)

// ---------------------------------------------------------- Editor panels ----

#let _icon(name) = box(baseline: 15%, image("icons/" + name + ".svg", height: 0.95em))

// Scene tree as in the editor's Scene dock. Each row is a dictionary
// (level, icon, name) with the optional keys `role` ("state", "machine",
// "actor") and `selected`.
#let scene-tree(..rows) = block(fill: editor-colors.background, radius: 6pt, inset: (x: 10pt, y: 12pt), {
  set text(font: sans, size: 16pt, fill: editor-colors.text)
  for r in rows.pos() {
    let color = if "role" in r { editor-colors.at(r.role) } else { editor-colors.text }
    block(
      width: 100%,
      above: 0pt,
      below: 2pt,
      inset: (left: 6pt + r.level * 20pt, y: 4pt, right: 10pt),
      radius: 3pt,
      fill: if r.at("selected", default: false) { editor-colors.selection } else { none },
      [#_icon(r.icon) #h(4pt) #text(fill: color, r.name)],
    )
  }
})

// Properties of a node as in the Inspector. `properties` is a list of pairs
// (name, value).
#let inspector(title, ..properties) = block(fill: editor-colors.background, radius: 6pt, inset: 14pt, {
  set text(font: sans, size: 16pt, fill: editor-colors.text)
  block(below: 12pt, title)
  grid(
    columns: (auto, auto),
    column-gutter: 18pt,
    row-gutter: 8pt,
    align: horizon,
    ..properties.pos().map(((k, v)) => (
      text(fill: editor-colors.label, k),
      box(fill: editor-colors.field, inset: (x: 10pt, y: 5pt), radius: 3pt, v),
    )).flatten()
  )
})

// Reference to a node as shown in the Inspector.
#let node-ref(name, role: "state") = [#_icon("Node") #h(2pt) #text(fill: editor-colors.at(role), name)]

// --------------------------------------------------------------- Graphics ----

// 16×16 sprite read from a demo project and scaled up without smoothing, for
// example sprite("/demos/courier/robot/robot.png").
#let sprite(path, scale: 6) = image(path, width: 16pt * scale, scaling: "pixelated")

// ------------------------------------------------------------ Screenshots ----

// Screenshots are generated with the capture tool; for editor screenshots a
// JSON file gives the position of the docks, in pixels.
#let _areas(name) = json("screenshots/" + name + ".json")

#let _marker(number) = box(
  width: 1.5em,
  height: 1.5em,
  radius: 50%,
  fill: colors.highlight-rule,
  align(center + horizon, text(size: 14pt, weight: "bold", fill: white, str(number))),
)

// Full-width screenshot (or of the given width). The areas listed in `areas`
// (dock names in the JSON file) are outlined and numbered.
#let screenshot(name, width: 100%, areas: (), border: true) = layout(space => {
  let w = if type(width) == ratio { space.width * width } else { width }
  let picture = image("screenshots/" + name + ".png", width: w)
  let measured = measure(picture)
  let scale = if areas.len() > 0 { measured.width / _areas(name).window.at(2) } else { 1 }
  box(
    stroke: if border { 1pt + colors.rule } else { none },
    radius: 4pt,
    clip: true,
    {
      picture
      for (i, area) in areas.enumerate() {
        let (x, y, aw, ah) = _areas(name).at(area)
        place(top + left, dx: x * scale, dy: y * scale,
          rect(width: aw * scale, height: ah * scale, stroke: 3pt + colors.highlight-rule, radius: 3pt))
        place(top + left, dx: x * scale + 8pt, dy: y * scale + 8pt, _marker(i + 1))
      }
    },
  )
})

// Crop of a screenshot: `area` is the name of a dock in the JSON file or a
// rectangle (x, y, width, height) in pixels.
#let crop(name, area, width: auto, height: auto) = {
  let (x, y, w, h) = if type(area) == str { _areas(name).at(area) } else { area }
  let whole = _areas(name).window
  let scale = if width != auto { width / w } else if height != auto { height / h } else { 0.75pt }
  box(width: w * scale, height: h * scale, clip: true, radius: 4pt, place(
    top + left,
    dx: -x * scale,
    dy: -y * scale,
    image("screenshots/" + name + ".png", width: whole.at(2) * scale, height: whole.at(3) * scale),
  ))
}

#let legend(..items) = grid(
  columns: (auto, 1fr),
  column-gutter: 12pt,
  row-gutter: 14pt,
  align: (center + horizon, left + horizon),
  ..items.pos().enumerate().map(((i, item)) => (_marker(i + 1), item)).flatten(),
)
