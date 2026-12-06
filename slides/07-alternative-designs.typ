// Lesson 7: alternative designs of the same game, their trade-offs, and type
// checks used for validation.
#import "theme.typ": *

#let demo = "/demos/courier"

#show: presentation.with(number: 7, title: "Alternative designs")

#cover(
  number: 7,
  title: [Alternative designs],
  subtitle: [Working designs compared, trade-offs, type checks for validation],
)

#let rule-table(columns, inset: (x: 12pt, y: 11pt), ..cells) = table(
  columns: columns,
  stroke: (x, y) => if y == 0 { (bottom: 1.5pt + colors.ink) } else { (bottom: 0.75pt + colors.rule) },
  inset: inset,
  ..cells,
)
#let engine-class(pos, name, members: (), ..args) = uml-class(pos, name, members: members, color: colors.ink, ..args)
#let signal-edge(..args) = edge(..args, "-|>", stroke: (paint: colors.ink, thickness: 1.3pt, dash: "dashed"))

// Lines of code of the given files, without blank lines and comments.
#let code-lines(..paths) = (
  paths.pos()
    .map(p => read(demo + "/" + p).split("\n").filter(l => l.trim() != "" and not l.trim().starts-with("#")).len())
    .sum()
)

#let enum-lines = code-lines("alternatives/enum_robot/enum_robot.gd")
#let state-lines = code-lines(
  "robot/states/robot_state.gd",
  "robot/states/robot_idle_state.gd",
  "robot/states/robot_move_state.gd",
  "robot/states/robot_charge_state.gd",
  "robot/states/robot_depleted_state.gd",
)
#let machine-lines = code-lines("common/state_machine/state.gd", "common/state_machine/state_machine.gd")

// ----------------------------------------------------------------- Overview ----

#slide[The project contains four alternative designs][
  #set text(size: 17pt)
  #rule-table(
    (auto, 1fr, auto),
    inset: (x: 10pt, y: 10pt),
    table.header([*Class*], [*Replaces*], [*Checked by*]),
    [#cls("EnumRobot")], [the state classes, with an `enum` and `match`], [`tests/match.gd`],
    [#cls("DirectSwitch")], [the `toggled` signal, with a call to the door], [`tests/match.gd`],
    [#cls("ParcelText")], [the overridden `describe`, with checks on the type], [`examples/type_checks.gd`],
    [#cls("FlaggedParcel")], [the `ExpressParcel` subclass, with a field], [`examples/flagged_parcel.gd`],
  )
  #v(0.4em)
  #note[The classes are in the `alternatives/` folder. `tests/match.gd` plays a match with `EnumRobot` and with `DirectSwitch`; the two examples print the same output as the classes used in the game.]
]

#slide[Criteria for the comparison][
  #set text(size: 19pt)
  + Number of classes to modify in order to add a state, a kind of parcel or a device.
  + Classes referred to by each class.
  + Errors detected by the parser or by the editor, and errors detected only during the game.
  + Amount of code, and number of places to read in order to follow one behaviour.
  #v(0.4em)
  #note[The comparisons that follow use these criteria. In general a design is better on some of them and worse on others.]
]

// ---------------------------------------------------------- Robot with enum ----

#section([The robot as an `enum`])

#slide[`EnumRobot` stores its mode in an `enum`][
  #side-by-side(
    ratios: (1.4fr, 1fr),
    alignment: top,
    code(demo + "/alternatives/enum_robot/enum_robot.gd", parts: ("class_name", "enum Mode", "@export_range", "var _mode", "func _unhandled_input"), highlight: ("enum Mode", "var _mode", "match _mode"), size: 12.5pt),
    [
      #set text(size: 18pt)
      `EnumRobot` extends `Robot` and uses its methods `move`, `stop`, `interact` and `dock`.

      #v(0.4em)
      Its scene contains no `StateMachine` and no state nodes.

      #v(0.4em)
      #note[The door of the game uses the same technique.]
    ],
  )
]

#slide[`_physics_process` contains a `match` on the mode][
  #side-by-side(
    ratios: (1.5fr, 1fr),
    alignment: top,
    code(demo + "/alternatives/enum_robot/enum_robot.gd", parts: ("func _physics_process",), highlight: ("Mode.IDLE:", "Mode.MOVE:", "Mode.CHARGE:", "Mode.DEPLETED:"), size: 11pt),
    [
      #set text(size: 18pt)
      Each branch contains the code of `physics_update` of the corresponding state.

      #v(0.4em)
      The checks are in the same order as in the states, so the priorities do not change.
    ],
  )
]

#slide[`_change_mode` performs the entry and exit actions][
  #code(demo + "/alternatives/enum_robot/enum_robot.gd", parts: ("func _change_mode",), highlight: ("undock()", "stop()", "power_off()"), size: 15pt)
  #v(0.4em)
  #set text(size: 18pt)
  - The method contains the exit action of `CHARGE` and the entry actions of the other modes.
  - The code of the `CHARGE` mode is in three methods: `_unhandled_input`, `_physics_process` and `_change_mode`.
]

#slide[The same test runs on both robots][
  #grid(
    columns: (1fr,),
    row-gutter: 12pt,
    code(demo + "/alternatives/enum_robot/enum_robot_demo.gd", parts: ("func _customize",), highlight: ("_replace(",), size: 12.5pt),
    code(demo + "/tests/match.gd", parts: ("const SCENES",), highlight: ("enum_robot",), size: 12.5pt),
  )
  #v(0.3em)
  #note[The demo scene loads the warehouse and replaces the robot with an `EnumRobot`. The test checks only the behaviour visible to the player, so it does not depend on the implementation.]
]

#slide[Comparison of the two robots][
  #set text(size: 17pt)
  #rule-table(
    (auto, 1fr, 1fr),
    inset: (x: 10pt, y: 10pt),
    table.header([], [#cls("EnumRobot")], [State pattern]),
    [*Lines of code*], [#enum-lines], [#state-lines, plus #machine-lines in `State` and `StateMachine`, which other objects can reuse],
    [*Code of one mode*], [one branch in each of three methods], [one class],
    [*Adding a mode*], [changes to the `enum` and to every `match`], [a new class and a new node],
    [*Parameters*], [in the robot (`speed`)], [in the state that uses them],
    [*Transitions*], [written in the code], [set in the Inspector],
  )
  #v(0.3em)
  #note[For four modes the `enum` requires less code. Each new mode adds a branch to every `match`, while in the State pattern it adds one class and leaves the others unchanged.]
]

// ------------------------------------------------------------ Direct switch ----

#section([A switch that calls the door])

#slide[`DirectSwitch` calls the door][
  #side-by-side(
    ratios: (1.4fr, 1fr),
    alignment: top,
    code(demo + "/alternatives/direct_switch/direct_switch.gd", parts: ("class_name", "@export var door", "func _on_interact"), highlight: ("@export var door", "door.set_open(_on)"), size: 13pt),
    [
      #set text(size: 18pt)
      The door is assigned from outside, in the same way as the robot of the HUD.

      #v(0.4em)
      The call to `set_open` appears in the code of the switch, so the effect of the lever can be read in a single file.
    ],
  )
]

#slide[Dependencies of the two switches][
  #grid(
    columns: (1fr,),
    row-gutter: 28pt,
    align(center, graph(
      spacing: (10em, 3em),
      engine-class((0, 0), "Switch", members: ("signal toggled",), name: <switch>),
      engine-class((1, 0), "Door", members: ("set_open(open)",), name: <door>),
      signal-edge(<switch>, <door>, label: event[`toggled`], label-side: left),
    )),
    align(center, graph(
      spacing: (10em, 3em),
      engine-class((0, 0), "DirectSwitch", members: ("door: Door",), name: <switch>),
      engine-class((1, 0), "Door", members: ("set_open(open)",), name: <door>),
      associates(<switch>, <door>, label: event[`door.set_open()`], label-side: left),
    )),
  )
  #v(0.6em)
  #set text(size: 18pt)
  - `Switch` does not refer to the door. The connection between its signal and the door is made in the scene of the level.
  - `DirectSwitch` has an attribute of type `Door` and can operate only a door.
]

#slide[Comparison of the two switches][
  #set text(size: 17pt)
  #rule-table(
    (auto, 1fr, 1fr),
    inset: (x: 10pt, y: 10pt),
    table.header([], [#cls("Switch") with a signal], [#cls("DirectSwitch")]),
    [*Classes referred to*], [no other device], [`Door`],
    [*Objects operated*], [any number, of any class, connected to `toggled`], [one door],
    [*Link to the door*], [in the scene of the level], [in the attribute `door`],
    [*Reading the effect*], [script of the switch and scene of the level], [script of the switch],
  )
  #v(0.3em)
  #note[The direct call is adequate when the switch always operates a door. The signal allows other kinds of object to be operated without modifying `Switch`.]
]

// ------------------------------------------------------------- Type checks ----

#section([Type checks or dynamic binding])

#slide[`ParcelText` checks the class of the parcel][
  #code(demo + "/alternatives/type_checks/parcel_text.gd", parts: ("static func describe",), highlight: ("parcel is ExpressParcel", "parcel as ExpressParcel"), size: 13pt)
  #v(0.4em)
  #set text(size: 18pt)
  - A single static function describes every parcel and uses `is` to recognise an express parcel.
  - In the game each class has its own `describe`; `ExpressParcel` overrides it and calls `super()`.
]

#slide[The two versions print the same text][
  #side-by-side(
    ratios: (1fr, 1fr),
    alignment: top,
    code(demo + "/examples/type_checks.gd", parts: ("func _initialize",), highlight: ("parcel.describe()", "ParcelText.describe(parcel)"), size: 11pt),
    code(demo + "/examples/type_checks.txt", lang: "text", label: "output", size: 11pt),
  )
  #v(0.3em)
  #note[The two versions differ when a subclass of `Parcel` is added.]
]

#slide[Adding a subclass of `Parcel`][
  #set text(size: 17pt)
  #rule-table(
    (auto, 1fr, 1fr),
    inset: (x: 10pt, y: 10pt),
    table.header([], [Dynamic binding], [Checks with `is`]),
    [*New subclass*], [overrides `describe`], [requires a new branch in `ParcelText` and in every other function that checks the type],
    [*Missing case*], [the inherited `describe` is used], [the parcel is described as an ordinary one, and no error is reported],
    [*Classes referred to*], [each class only by itself], [`ParcelText` refers to every subclass],
  )
  #v(0.3em)
  #note[With dynamic binding the method to run is selected by the class of the object. With `is` the selection is written by hand, and it must be updated whenever the hierarchy changes.]
]

#slide[`FlaggedParcel` uses a field instead of a subclass][
  #side-by-side(
    ratios: (2.8fr, 1fr),
    alignment: top,
    code(demo + "/alternatives/flagged_parcel/flagged_parcel.gd", parts: ("func _init", "func get_reward", "func describe"), highlight: ("_deadline > 0.0",), size: 11pt),
    [
      #set text(size: 18pt)
      An ordinary parcel has a deadline of zero.

      #v(0.4em)
      The methods whose result depends on the kind of parcel test the value of `_deadline`.
    ],
  )
]

#slide[`FlaggedParcel` gives the same results][
  #code(demo + "/examples/flagged_parcel.gd", parts: ("func _initialize",), highlight: ("FlaggedParcel.new(",), size: 14pt)
  #v(0.2em)
  #code(demo + "/examples/flagged_parcel.txt", lang: "text", label: "output", size: 14pt)
]

#slide[Comparison of the field and the subclass][
  #set text(size: 17pt)
  #rule-table(
    (auto, 1fr, 1fr),
    inset: (x: 10pt, y: 10pt),
    table.header([], [#cls("ExpressParcel") subclass], [#cls("FlaggedParcel")]),
    [*Classes*], [two], [one],
    [*Tests on the kind*], [none], [`if _deadline > 0.0` in every method concerned],
    [*Inconsistent values*], [not possible, since `Parcel` has no bonus], [a bonus without a deadline is accepted],
    [*Another special kind*], [another subclass], [another field and further tests],
  )
  #v(0.3em)
  #note[The field requires less code for a single variant. With more variants, or with variants that change several methods, the tests spread across the class; subclasses keep the code of each variant separate.]
]

// --------------------------------------------------- Checks for validation ----

#section([Type checks for validation])

#slide[The interactor converts the areas it finds][
  #code(demo + "/robot/interactor.gd", parts: ("func _find_nearest",), highlight: ("area as Interactable", "# The collision mask"), dim: true, size: 13pt)
  #v(0.3em)
  #note[`get_overlapping_areas` returns objects of type `Area2D`. The collision mask ensures that they are `Interactable` objects, and `as` gives them that static type. The calls that follow use dynamic binding.]
]

#slide[`StateMachine` reports configuration errors in the editor][
  #side-by-side(
    ratios: (1.9fr, 1fr),
    alignment: top,
    code(demo + "/common/state_machine/state_machine.gd", parts: ("@tool", "@export var initial_state", "func _get_configuration_warnings"), highlight: ("@tool", "update_configuration_warnings()", "not child is State"), size: 11pt),
    [
      #align(center, crop("editor-machine-warnings-large", (15, 185, 402, 350), width: 8.5cm))
      #v(0.2em)
      #set text(size: 16pt)
      In this scene `Wait` has no state script and `initial_state` is not set. The Scene dock shows a warning icon next to the machine.
    ],
  )
]

#slide[`StateMachine` checks transitions with assertions][
  #code(demo + "/common/state_machine/state_machine.gd", parts: ("func _change_state",), highlight: ("assert(",), dim: true, size: 13pt)
  #v(0.3em)
  #set text(size: 18pt)
  - If a transition is not set in the Inspector, or refers to a node outside the machine, the game stops with an error message.
  - `assert` is executed when the game is run from the editor and in debug exports, not in release exports.
]

#slide[Summary of the checks][
  #set text(size: 16pt)
  #rule-table(
    (auto, auto, 1fr),
    inset: (x: 10pt, y: 10pt),
    table.header([*Mechanism*], [*When*], [*Used for*]),
    [static types, dynamic binding], [when the script is parsed], [choosing the behaviour of an object],
    [configuration warnings], [while the scene is edited], [how nodes are combined in a scene],
    [`assert`], [while playing, in debug builds], [conditions that must never fail],
    [`is`, `as`], [while playing], [objects coming from generic engine methods],
    [`has_method`], [while playing], [rarely; the parser checks neither the name nor the arguments],
  )
]

#slide[Design choices in the game][
  #set text(size: 16pt)
  #rule-table(
    (auto, auto, 1fr),
    inset: (x: 10pt, y: 10pt),
    table.header([*Decision*], [*Chosen*], [*Reason*]),
    [behaviour of the robot], [State pattern], [states with parameters and with entry and exit actions; new states are expected],
    [behaviour of the door], [`enum` and `match`], [four phases, one method, no parameters],
    [switch and door], [signal], [the switch does not refer to the objects it operates],
    [description of a parcel], [dynamic binding], [each class provides its own description],
    [express parcel], [subclass], [it changes how the reward is computed],
    [kinds of parcel], [resource], [they differ only in values],
  )
]
