// Lesson 2: GDScript for C++ programmers.
#import "theme.typ": *

#let demo = "/demos/courier"

#show: presentation.with(number: 2, title: "GDScript for C++ programmers")

#cover(
  number: 2,
  title: [GDScript for C++ programmers],
  subtitle: [Classes, inheritance, types and memory],
)

#let card(body) = block(inset: 16pt, radius: 6pt, fill: colors.panel, width: 100%, body)

#let comparison(..rows) = {
  set text(size: 17pt)
  table(
    columns: (1.1fr, 1fr, 1fr),
    stroke: (x, y) => if y == 0 { (bottom: 1.5pt + colors.ink) } else { (bottom: 0.75pt + colors.rule) },
    inset: (x: 10pt, y: 10pt),
    table.header([], [*C++*], [*GDScript*]),
    ..rows,
  )
}

// --------------------------------------------------------------- Classes ----

#section([Classes])

#slide[A script file defines a class][
  #side-by-side(
    ratios: (1fr, 1fr),
    alignment: top,
    code(demo + "/robot/battery.gd", parts: ("class_name", "var _capacity", "func _init", "func get_charge", "func is_empty"), highlight: ("class_name", "func _init"), size: 13pt),
    code(demo + "/cpp/battery.h", parts: ("class Battery", "double get_charge", "bool is_empty", "private:"), lang: "cpp", highlight: ("explicit Battery",), size: 13pt),
  )
  #v(0.3em)
  #note[`class_name` gives the class a global name, `_init` is the constructor. The base class `RefCounted` determines how the object is freed.]
]

#slide[Objects are created with `new` and used through references][
  #side-by-side(
    ratios: (1.4fr, 1fr),
    alignment: top,
    code(demo + "/examples/values.gd", parts: ("var battery",), highlight: ("Battery.new",)),
    [
      #set text(size: 19pt)
      `Battery.new(100.0)` creates the object, calls `_init` with the given arguments and returns a reference.

      #v(0.4em)
      A variable of class type always holds a reference, as a pointer does in C++: `same` and `battery` refer to the same object.

      #v(0.4em)
      #note[There is no `delete`: how the object is freed is covered later in this lesson.]
    ],
  )
]

#slide[Static typing is optional in GDScript and required in the course][
  #side-by-side(
    ratios: (1.5fr, 1fr),
    alignment: top,
    code(demo + "/robot/robot.gd", parts: ("func move",), highlight: ("var speed_factor: float", "var drain_factor: float"), size: 12pt),
    [
      #set text(size: 17pt)
      With types, many errors are reported by the editor before running the game.

      #v(0.3em)
      In the course projects, the setting `untyped_declaration` is set to Error: a declaration without a type does not compile.

      #v(0.3em)
      #note[`var x := 1.0` declares a variable whose type is inferred from the value.]
    ],
  )
]

#slide[Several C++ features have no direct counterpart][
  #comparison(
    [*Access control*], [`public`, `protected`, `private`], [none; a leading `_` marks private members by convention],
    [*Overloading*], [several functions with the same name], [not allowed; default parameter values are used instead],
    [*Headers*], [declaration and definition separated], [one file per class, with no declarations],
    [*Static members*], [`static`], [`static func`, `static var`],
    [*Constants*], [`const`], [`const`, and `@export` for values set in the editor],
  )
  #v(0.4em)
  #note[A member whose name starts with `_` can still be used from other classes. The convention is respected throughout the course and in the project.]
]

// ----------------------------------------------------------- Inheritance ----

#section([Inheritance])

#slide[A class extends a single base class][
  #side-by-side(
    ratios: (1fr, 1fr),
    alignment: top,
    code(demo + "/parcels/express_parcel.gd", parts: ("class_name", "var _deadline", "func _init", "func get_reward"), highlight: ("extends Parcel", "super("), size: 13pt),
    code(demo + "/cpp/parcel.h", parts: ("class ExpressParcel", "int get_reward(double seconds)", "private:"), lang: "cpp", highlight: ("public Parcel", ": Parcel(type", "Parcel::get_reward"), size: 12pt),
  )
  #v(0.3em)
  #note[`super(…)` calls the constructor of the base class; `super(seconds)` inside `get_reward` calls the version of `Parcel`, like `Parcel::get_reward` in C++.]
]

#slide[The base constructor runs only if it is called explicitly][
  #code(demo + "/parcels/express_parcel.gd", parts: ("func _init",), highlight: ("super(type, destination)",))
  #v(0.5em)
  #set text(size: 18pt)
  #grid(
    columns: (1fr,),
    row-gutter: 12pt,
    card[If `_init` does not call `super(…)`, the constructor of `Parcel` is skipped, even though it has required parameters, and `_type` stays `null`. No error is reported.],
    card[A subclass without `_init` uses the constructor of the base class. Initializers of attributes always run.],
    card[The same holds for `_ready`: a subclass that overrides it must call `super()` to run the version of the base class.],
  )
]

#slide[Every method can be overridden and is called with dynamic binding][
  #side-by-side(
    ratios: (1fr, 1fr),
    alignment: top,
    code(demo + "/examples/dynamic_binding.gd", parts: ("var parcels",), highlight: ("parcel.describe()",), size: 13pt),
    code(demo + "/cpp/dynamic_binding.cpp", parts: ("std::vector",), lang: "cpp", highlight: ("parcel->describe()",), size: 13pt),
  )
  #v(0.3em)
  #code(demo + "/examples/dynamic_binding.txt", lang: "text", label: "output", size: 13pt)
  #v(0.2em)
  #note[In C++ dynamic binding requires `virtual`. In GDScript every method of a script is bound dynamically.]
]

#slide[Abstract classes and methods are marked with `@abstract`][
  #side-by-side(
    ratios: (1.4fr, 1fr),
    alignment: top,
    code(demo + "/interactables/interactable.gd", parts: ("@abstract", "func interact", "func can_interact", "@abstract func"), highlight: ("@abstract",), size: 14pt),
    [
      #set text(size: 18pt)
      An abstract method has no body, like a pure virtual function (`= 0`) in C++.

      #v(0.4em)
      `Interactable.new()` is rejected when the script is compiled.

      #v(0.4em)
      A subclass that does not implement every abstract method must be abstract as well.
    ],
  )
]

#slide[GDScript has neither interfaces nor multiple inheritance][
  #set text(size: 19pt)
  #grid(
    columns: (1fr,),
    row-gutter: 16pt,
    card[*A class has exactly one base class.* Every class derives, directly or not, from `Object`.],
    card[*There are no interfaces or traits.* An abstract class with abstract methods plays the role of an interface, within the limits of single inheritance.],
    card[*Behaviour shared by unrelated classes* is obtained by composition: the object contains a component that provides it.],
  )
]

// ------------------------------------------------------------------ Types ----

#section([Types and references])

#slide[`is` checks the type of an object, `as` converts the reference][
  #code(demo + "/robot/interactor.gd", parts: ("func _find_nearest",), highlight: ("as Interactable",), size: 14pt)
  #v(0.3em)
  #set text(size: 17pt)
  - `x is T` is true if `x` is an instance of `T` or of a subclass.
  - `x as T` returns `null` if the conversion fails at run time, like `dynamic_cast` on a pointer. A conversion that can never succeed is a compilation error.
  #note[Here the collision mask guarantees that every area is an `Interactable`; the conversion only gives the reference the right static type.]
]

#slide[Built-in types are copied, objects are shared][
  #side-by-side(
    ratios: (1fr, 1fr),
    alignment: top,
    code(demo + "/examples/values.gd", parts: ("func _initialize",), size: 13pt),
    code(demo + "/cpp/values.cpp", parts: ("int main",), lang: "cpp", size: 13pt),
  )
  #v(0.3em)
  #code(demo + "/examples/values.txt", lang: "text", label: "output", size: 13pt)
  #v(0.2em)
  #note[`int`, `float`, `bool`, `String` and vectors such as `Vector2` are copied. Objects, `Array` and `Dictionary` are shared.]
]

// ----------------------------------------------------------------- Memory ----

#section([Memory])

#slide[The base class determines how an object is freed][
  #set text(size: 17pt)
  #table(
    columns: (auto, 1fr, 1fr),
    stroke: (x, y) => if y == 0 { (bottom: 1.5pt + colors.ink) } else { (bottom: 0.75pt + colors.rule) },
    inset: (x: 10pt, y: 10pt),
    table.header([*Base class*], [*Freed*], [*In Courier*]),
    [`Object`], [explicitly, with `free()`], [not used directly],
    [`RefCounted`], [automatically, when the last reference disappears], [`Battery`, `Parcel`],
    [`Resource`], [like `RefCounted`; it can also be saved to a file and edited in the Inspector], [`ParcelType`],
    [`Node`], [together with the scene tree it belongs to, or with `queue_free()`], [`Robot`, `Shelf`, `Sweeper`],
  )
  #v(0.4em)
  #note[A class that does not need to be in the scene tree usually derives from `RefCounted`, or from `Resource` if it describes data.]
]

#slide[A `RefCounted` object is freed at its last reference][
  #side-by-side(
    ratios: (1.5fr, 1fr),
    alignment: top,
    code(demo + "/examples/memory.gd", parts: ("func _initialize",), highlight: ("    parcel = null", "    carried = null", "if true:"), size: 12pt),
    code(demo + "/examples/memory.txt", lang: "text", label: "output", size: 12pt),
  )
  #v(0.3em)
  #note[`weakref` creates a reference that does not keep the object alive: it is used here only to observe when the object is freed.]
]

#slide[In C++ the same behaviour is given by `shared_ptr`][
  #code(demo + "/cpp/memory.cpp", parts: ("int main",), lang: "cpp", size: 12pt)
  #v(0.3em)
  #note[References behave like `std::shared_ptr`, and `WeakRef` like `std::weak_ptr`. As with `shared_ptr`, two objects referring to each other are never freed.]
]

#slide[Nodes are freed together with their parent][
  #set text(size: 19pt)
  #grid(
    columns: (1fr,),
    row-gutter: 16pt,
    card[*The scene tree owns the nodes.* When a node is freed, all its children are freed too.],
    card[*`queue_free()` frees the node at the end of the current frame*, after the code still running on it has finished. Until then the node remains valid.],
    card[*A node removed from the tree with `remove_child` is not freed*: it must be added back or freed explicitly.],
  )
]

// ------------------------------------------------------- Initialization ----

#section([Initialization])

#slide[Attribute initializers run when the object is created][
  #code(demo + "/robot/robot.gd", parts: ("var battery", "var _parcel", "@onready"), highlight: ("var battery", "@onready"), size: 15pt)
  #v(0.4em)
  #set text(size: 18pt)
  - `battery` is created together with the robot, before the robot is added to the scene tree.
  - `@onready` attributes are initialized just before `_ready`, when the children of the node are available.
  - `%Sprite2D` refers to the node of the scene marked with the unique name `Sprite2D`.
]

#slide[The engine calls `_ready` on the children before the parent][
  #side-by-side(
    ratios: (1fr, 1.2fr),
    scene-tree(
      (level: 0, icon: "CharacterBody2D", name: "Robot"),
      (level: 1, icon: "Sprite2D", name: "Sprite2D"),
      (level: 1, icon: "Area2D", name: "Interactor"),
      (level: 1, icon: "Node", name: "StateMachine"),
      (level: 2, icon: "Node", name: "Idle"),
    ),
    [
      #set text(size: 18pt)
      + Constructor and attribute initializers, for each node.
      + The nodes enter the scene tree, from the root down.
      + `@onready` attributes and `_ready`, from the leaves up: `Idle` and the other children first, `Robot` last.

      #v(0.4em)
      #note[When `_ready` runs, the children of the node are ready and can be used.]
    ],
  )
]

#slide[`@export` attributes are set from the Inspector][
  #code(demo + "/robot/states/robot_move_state.gd", parts: ("@export_range",), highlight: ("@export",), size: 15pt)
  #v(0.6em)
  #set text(size: 18pt)
  - An exported attribute can be a number, a resource such as a `ParcelType`, or a reference to another node, such as the state to enter.
  - The values set in the Inspector are saved in the scene and assigned after the initializers, before `_ready`.
]

// ------------------------------------------------------------------ Style ----

#section([Style])

#slide[Names follow the GDScript style guide][
  #set text(size: 17pt)
  #table(
    columns: (1fr, auto, 1fr),
    stroke: (x, y) => if y == 0 { (bottom: 1.5pt + colors.ink) } else { (bottom: 0.75pt + colors.rule) },
    inset: (x: 10pt, y: 9pt),
    table.header([*Element*], [*Style*], [*Example*]),
    [Classes and nodes], [PascalCase], [`ExpressParcel`],
    [Files], [snake_case], [`express_parcel.gd`],
    [Functions and variables], [snake_case], [`get_reward`, `drain_rate`],
    [Private members], [leading `_`], [`_deadline`],
    [Constants and enum values], [CONSTANT_CASE], [`LOW_CHARGE`, `Phase.OPEN`],
    [Signals], [past tense], [`charge_changed`, `depleted`],
  )
]

#slide[The members of a class follow a fixed order][
  #side-by-side(
    ratios: (1fr, 1.2fr),
    alignment: top,
    [
      #set text(size: 17pt)
      + `class_name`, `extends`, documentation
      + signals, enums, constants
      + `@export` attributes
      + other attributes
      + `@onready` attributes
      + overridden engine methods (`_init`, `_ready`, …)
      + other public methods
      + private methods
    ],
    code(demo + "/ui/hud.gd", parts: ("class_name", "const LOW_CHARGE", "@export var", "@onready var _battery_bar"), size: 11pt),
  )
  #v(0.3em)
  #note[In `hud.gd` the attributes are followed by `_ready`, the public methods and the private signal handlers. Comments starting with `##` document the members and are shown by the editor.]
]

#slide[Next lesson: composition and signals][
  #set text(size: 20pt)
  #grid(
    columns: (1fr,),
    row-gutter: 14pt,
    [Objects built from components, and the difference between composition and aggregation.],
    [Signals and the Observer pattern; how nodes communicate.],
  )
]
