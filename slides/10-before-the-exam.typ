// Lesson 10: checking the project against the constraints, preparing the
// archive, writing the report.
#import "theme.typ": *

#let demo = "/demos/courier"

#show: presentation.with(number: 10, title: "Before the exam")

#cover(
  number: 10,
  title: [Before the exam],
  subtitle: [Checking the project, preparing the archive, writing the report],
)

#let rule-table(columns, inset: (x: 12pt, y: 11pt), ..cells) = table(
  columns: columns,
  stroke: (x, y) => if y == 0 { (bottom: 1.5pt + colors.ink) } else { (bottom: 0.75pt + colors.rule) },
  inset: inset,
  ..cells,
)

// Commands typed in a terminal, with their output (if any) in grey.
#let shell(commands, output: none, size: 14pt) = block(
  width: 100%,
  fill: colors.panel,
  radius: 6pt,
  inset: (x: 18pt, y: 14pt),
  {
    set text(size: size)
    set par(leading: 0.6em)
    raw(commands, lang: "bash", block: true)
    if output != none {
      v(0.3em)
      text(fill: colors.muted, raw(output, block: true))
    }
  },
)

// A passage of a report, set apart from the text of the slide.
#let sample(body, size: 16pt) = block(
  width: 100%,
  inset: (x: 18pt, y: 14pt),
  radius: 6pt,
  stroke: (left: 4pt + colors.faint),
  fill: colors.panel,
  text(size: size, body),
)

// ---------------------------------------------------------------- Checking ----

#section([Checking the project])

#slide[How the project is evaluated][
  #set text(size: 19pt)
  - If a mandatory constraint is not met, the project fails.
  - If all of them are met, the project passes. The grade then grows with the additional features, judged by their relevance, usefulness, complexity and code quality.
  - The report counts less than the features. It is judged by completeness, clarity and cohesion.
  #v(0.4em)
  #note[The specification lists the constraints. Most of them can be checked on the code before the delivery, as shown in the following slides.]
]

#slide[Constraints that can be checked on the code][
  #set text(size: 16pt)
  #rule-table(
    (auto, 1fr),
    inset: (x: 10pt, y: 9pt),
    table.header([*Constraint*], [*Check*]),
    [it runs without errors on Godot 4.7.2], [play every scene and read the Debugger's _Errors_ tab],
    [static typing], [the typing settings of the skeleton are unchanged],
    [private members], [no access to a `_` member of another object],
    [no type checks for control flow], [each `is`, `get_class` and `has_method` has a reason],
    [states separated from the game], [the states use only their actor, the components and signals],
    [physical interactions], [handled by collision layers and masks],
    [actors configured in the editor], [each actor is an inherited scene; none is built in code],
  )
]

#slide[The typing settings are in `project.godot`][
  #side-by-side(
    ratios: (1fr, 1.2fr),
    code(demo + "/project.godot", parts: ("[debug]", "gdscript/warnings"), lang: "ini", highlight: ("untyped_declaration",), size: 16pt),
    [
      #set text(size: 18pt)
      The value `2` stands for _Error_. A declaration without a type, such as `var speed = 60.0`, stops the parser.

      #v(0.4em)
      In the editor the setting is under _Project Settings › Debug › GDScript › Untyped Declaration_, visible with _Advanced Settings_ on.

      #v(0.4em)
      #note[A declaration with `:=` has an inferred type, so the parser accepts it.]
    ],
  )
]

#slide[Searching the code for private members and type checks][
  #set text(size: 17pt)
  #shell(
    "grep -rnE '[A-Za-z0-9_)]\\._[a-z]' --include=*.gd .",
  )
  #v(0.1em)
  The first command lists accesses such as `robot._speed`. On Courier it finds nothing.
  #v(0.3em)
  #shell(
    "grep -rnE '\\bis [A-Z]|get_class\\(|has_method\\(' --include=*.gd --exclude-dir=tests .",
    output: "common/state_machine/state_machine.gd:55:        if not child is State:\nalternatives/type_checks/parcel_text.gd:9:    if parcel is ExpressParcel:",
  )
  #v(0.1em)
  The first result checks the configuration of a scene in the editor. The second is the alternative to dynamic binding kept in `alternatives/`.
]

#slide[Reading the search results][
  #set text(size: 18pt)
  - The commands run in a terminal on Linux and macOS, and in Git Bash on Windows. Editors such as VS Code accept the same patterns in their search with regular expressions enabled.
  - A search finds candidates, and each result has to be read. `super._ready()` matches the first pattern and is correct.
  - A type check that chooses the behaviour of an object should become a method overridden by the subclasses.
]

#slide[The states use only their actor][
  #side-by-side(
    ratios: (1.1fr, 1fr),
    alignment: top,
    [
      #code(demo + "/robot/states/robot_state.gd", parts: ("class_name", "@onready var _robot"), highlight: ("owner as Robot",), size: 14pt)
      #v(0.2em)
      #shell(
        "grep -rnE \\\n  'get_tree|get_node|get_parent|get_nodes_in_group|\\$|%[A-Z]' \\\n  robot/states",
        size: 12.5pt,
      )
    ],
    [
      #set text(size: 17pt)
      The robot's states reach the robot through `owner`, and call its methods.

      #v(0.4em)
      The search on `robot/states` finds nothing. In a state, each of these calls is a reference to another part of the scene and needs a reason.

      #v(0.4em)
      #note[The other parts of the game learn about the robot through the signals of `Robot` and `Battery`.]
    ],
  )
]

#slide[Collision layers decide who detects whom][
  #side-by-side(
    ratios: (1fr, 1.2fr),
    alignment: top,
    code(demo + "/project.godot", parts: ("[layer_names]", "2d_physics/layer_1"), lang: "ini", size: 15pt),
    [
      #set text(size: 16pt)
      #rule-table(
        (auto, auto, auto),
        inset: (x: 10pt, y: 9pt),
        table.header([*Node*], [*Layer*], [*Mask*]),
        [`Robot`], [robot], [world],
        [`Interactor`], [none], [interactables],
        [`Interactable`], [interactables], [none],
      )
      #v(0.3em)
      #note[The interactor only receives the areas on the _interactables_ layer, so its code checks no types.]
    ],
  )
]

#slide[Errors and warnings while playing][
  #set text(size: 18pt)
  - _Run Current Scene_ (F6) plays a single scene, so each actor can be tried on its own.
  - The _Errors_ tab of the Debugger lists errors and warnings with the line that caused them. A delivered project shows none.
  - Situations that are rarely reached deserve a try: the end of a match, a restart, the pause menu, two actors in the same place.
  #v(0.4em)
  #note[Courier also checks these situations with scripts such as `tests/match.gd`, which plays a match without a window.]
]

// ---------------------------------------------------------------- Delivery ----

#section([Preparing the archive])

#slide[Contents of the archive][
  #side-by-side(
    ratios: (1fr, 1.3fr),
    alignment: top,
    block(width: 100%, fill: colors.panel, radius: 6pt, inset: (x: 18pt, y: 14pt), {
      set text(size: 16pt)
      set par(leading: 0.7em)
      raw("delivery.zip\n├── report.md\n├── report.pdf\n├── diagrams/\n└── courier/\n    ├── project.godot\n    ├── interactables/\n    ├── level/\n    ├── robot/\n    └── ...", block: true)
    }),
    [
      #set text(size: 18pt)
      - A single zip file, containing the report both in Markdown and as a PDF, the images used by the report, and the folder of the Godot project.
      - The `.godot` folder is left out. It is a cache that the editor rebuilds when it opens the project: in Courier it takes 2.8 MB, the project 0.7 MB.
      - Exported games, executables and other files that are not needed are also left out.
    ],
  )
]

#slide[Creating the archive][
  #set text(size: 18pt)
  On Linux and macOS, from the folder that contains the report and the project:
  #v(0.2em)
  #shell("zip -r delivery.zip report.md report.pdf diagrams courier -x 'courier/.godot/*'", size: 15pt)
  #v(0.4em)
  On Windows, copy the project folder, delete `.godot` from the copy, select the copy, the report files and the images, then choose _Compress to ZIP file_.
  #v(0.4em)
  #note[The maximum size and the delivery page are given in the specification.]
]

#slide[Checking the archive][
  #set text(size: 18pt)
  + Extract the archive into an empty folder.
  + Open the extracted project with Godot 4.7.2 (_Import_ in the Project Manager) and play it.
  + After the upload, download the file from Moodle and check that it opens.
  #v(0.4em)
  #note[The first two steps were run on the archive of Courier: the editor rebuilt `.godot` and the match test passed.]
]

// ------------------------------------------------------------------ Report ----

#section([Writing the report])

#slide[The report template][
  #side-by-side(
    ratios: (1fr, 1fr),
    alignment: top,
    [
      #set text(size: 18pt)
      The skeleton contains `report.md`, a Markdown template that must be used. The delivered file keeps its sections, in the same order and with the same titles, translated if the report is in English.

      #v(0.4em)
      Each section starts with a comment that explains what it should contain. Comments do not appear in the PDF.

      #v(0.4em)
      Both the Markdown file and the PDF generated from it are delivered. The PDF has at most 4 pages, in Italian or English.
    ],
    [
      #set text(size: 16pt)
      #rule-table(
        (1fr,),
        inset: (x: 10pt, y: 8pt),
        table.header([*Sections*]),
        [Introduction],
        [Class hierarchies and scene structure],
        [Polymorphism],
        [Composition],
        [Additional features],
        [Hours],
        [Changes since the previous delivery (if any)],
      )
    ],
  )
]

#slide[From Markdown to PDF][
  #set text(size: 18pt)
  #shell("pandoc report.md -o report.pdf", size: 16pt)
  #v(0.3em)
  - Pandoc uses a LaTeX installation to produce the PDF. Markdown extensions for editors such as VS Code export to PDF as well.
  - Images are included with `![Caption](diagrams/states.png)`, with the file in a folder next to the report.
  - Before the delivery, check the PDF: images, tables and number of pages.
]

#slide[A class diagram with a commentary][
  #side-by-side(
    ratios: (1fr, 1.25fr),
    alignment: top,
    align(center, graph(
      spacing: (0.5em, 3em),
      uml-class((1.5, 0), "Interactable", abstract: true, members: ("interact(robot)", "can_interact(robot)", "*_on_interact(robot)"), name: <base>),
      uml-class((0, 1), "Shelf", name: <shelf>),
      uml-class((1, 1), "Bay", name: <bay>),
      uml-class((2, 1), "Charger", name: <charger>),
      uml-class((3, 1), "Switch", name: <switch>),
      inherits(<shelf>, <base>),
      inherits(<bay>, <base>),
      inherits(<charger>, <base>),
      inherits(<switch>, <base>),
    )),
    sample(size: 15pt)[
      The objects the robot can use share the abstract class `Interactable`, which follows the Template Method pattern. `interact` first asks `can_interact` whether the interaction is possible, then calls `_on_interact`. Only the shelf, the bay and the charger override `can_interact`, because the switch can always be used. The robot's `Interactor` chooses the nearest object and calls `interact`, so a new kind of object needs a subclass and an inherited scene, and the robot's code does not change.
    ],
  )
]

#slide[What the text adds to the diagram][
  #set text(size: 17pt)
  #rule-table(
    (1fr, auto),
    inset: (x: 10pt, y: 9pt),
    table.header([*Information*], [*Where*]),
    [names of classes and methods, abstract methods, inheritance], [diagram],
    [why the hierarchy has this shape], [text],
    [which methods a new subclass has to provide], [text],
    [patterns used and the problem they solve], [text],
    [alternatives that were considered and why they were dropped], [text],
  )
  #v(0.4em)
  #note[A list of classes and methods repeats the diagram. Well-chosen names make most methods clear without a description.]
]

#slide[The structure of a scene][
  #side-by-side(
    ratios: (1fr, 1.15fr),
    align(center, crop("editor-shelf-large", (15, 185, 402, 285), width: 11cm)),
    [
      #set text(size: 17pt)
      A screenshot of the Scene dock shows inherited nodes in yellow, so it answers the template's request directly.

      #v(0.4em)
      #sample(size: 15pt)[
        `shelf.tscn` inherits from `interactable.tscn`. It changes the texture of `Sprite2D` and adds `ParcelSprite`, `ExpressMark` and the static body `Body`.
      ]
    ],
  )
]

#slide[Describing polymorphism][
  #set text(size: 18pt)
  - The section names the polymorphic methods, the classes that override them, and what the project gains from them.
  - States that differ only in a parameter, or simple getters, are trivial uses and need no description.
  - If a design pattern is used, the section names it and the problem it solves.
  #v(0.3em)
  #sample(size: 15pt)[
    `physics_update` is abstract in `State`. In `RobotMoveState` it moves the robot, which consumes the battery. In `RobotChargeState` it charges the battery at the charger and switches to `Idle` when the battery is full. `StateMachine` calls it on the current state without knowing which one it is.
  ]
]

#slide[Tables show reuse compactly][
  #set text(size: 16pt)
  #rule-table(
    (auto, 1fr, 1fr, 1fr),
    inset: (x: 10pt, y: 9pt),
    table.header([*Kind of parcel*], [*Bay A*], [*Bay B*], [*Bay C*]),
    [`standard.tres`], [`Shelf1`], [`Shelf4` (express, 20 s), `Shelf8`], [`Shelf6`],
    [`fragile.tres`], [`Shelf7` (express, 25 s)], [`Shelf2`], [],
    [`heavy.tres`], [`Shelf5`], [], [`Shelf3`],
  )
  #v(0.4em)
  #note[The eight shelves of the warehouse are instances of the same scene, configured with three resources. In the report, a table with the actors on the rows and the states on the columns shows which states are shared and with which parameters.]
]

#slide[Features that are not evident when playing][
  #set text(size: 18pt)
  - A feature that cannot be seen during a match may go unnoticed during the evaluation, so the report should point it out.
  - In Courier, the shelf shows its parcel in the editor, and the state machine reports a wrong configuration in the Scene dock. Neither appears while playing.
  - A few screenshots help, each with a sentence that says what it shows.
]

#slide[Hours and language][
  #set text(size: 18pt)
  - The hours section lists the activities with the hours planned and the hours spent. A difference of more than 10% deserves a short explanation; it does not lower the grade.
  - Evident language errors, such as missing punctuation or frequent typos, are penalised. A spell checker catches most of them.
  - Class, method and file names are written as in the code, in monospace (`` `Interactable` ``).
]

#slide[A project delivered again][
  #set text(size: 18pt)
  - After a failed evaluation, the report must contain the section on the changes since the previous delivery.
  - The section takes the weak points listed in the evaluation one by one and explains how each was addressed.
  - Without this section the project is not evaluated again and keeps the previous grade.
]

#slide[Before uploading][
  #set text(size: 16pt)
  #rule-table(
    (1fr, auto),
    inset: (x: 10pt, y: 8pt),
    table.header([*Check*], [*Done with*]),
    [no errors or warnings in the Debugger], [every scene played],
    [typing settings unchanged], [`project.godot`],
    [no access to private members, type checks justified], [search in the code],
    [states without references to the rest of the game], [search in the states folder],
    [report with the structure of the template], [`report.md`],
    [PDF generated from `report.md`, at most 4 pages], [the PDF],
    [archive with the report, its images and the project, without `.godot`], [extraction into an empty folder],
    [upload], [download from Moodle],
  )
]
