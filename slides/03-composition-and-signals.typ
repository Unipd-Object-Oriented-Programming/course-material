// Lesson 3: composition, components, signals and the Observer pattern.
#import "theme.typ": *

#let demo = "/demos/courier"

#show: presentation.with(number: 3, title: "Composition and signals")

#cover(
  number: 3,
  title: [Composition and signals],
  subtitle: [Components, dependencies and the Observer pattern],
)

#let card(body) = block(inset: 16pt, radius: 6pt, fill: colors.panel, width: 100%, body)
#let engine-class(pos, name, members: (), ..args) = uml-class(pos, name, members: members, color: colors.ink, ..args)

// ------------------------------------------------------------ Composition ----

#section([Composition])

#slide[The robot is made of parts][
  #side-by-side(
    ratios: (1fr, 1.3fr),
    scene-tree(
      (level: 0, icon: "CharacterBody2D", name: "Robot", role: "actor"),
      (level: 1, icon: "Sprite2D", name: "Sprite2D"),
      (level: 1, icon: "Sprite2D", name: "ParcelSprite"),
      (level: 1, icon: "CollisionShape2D", name: "CollisionShape2D"),
      (level: 1, icon: "Area2D", name: "Interactor"),
      (level: 2, icon: "CollisionShape2D", name: "CollisionShape2D"),
      (level: 1, icon: "Node", name: "StateMachine", role: "machine"),
      (level: 1, icon: "AnimationPlayer", name: "AnimationPlayer"),
      (level: 1, icon: "Node", name: "StateAnimator"),
    ),
    [
      #set text(size: 19pt)
      Each child node provides one aspect of the robot: drawing, collisions, interaction with objects, behaviour, animation.

      #v(0.4em)
      The battery is not a node: it is a plain object created by the script of the robot.

      #v(0.4em)
      #note[`Robot` itself only coordinates its parts and offers operations such as `move`, `pick_up` and `dock`.]
    ],
  )
]

#slide[Inheritance models "is a", composition models "has a"][
  #set text(size: 18pt)
  #table(
    columns: (1fr, 1fr),
    stroke: (x, y) => if y == 0 { (bottom: 1.5pt + colors.ink) } else { (bottom: 0.75pt + colors.rule) },
    inset: (x: 12pt, y: 11pt),
    table.header([*Inheritance*], [*Composition*]),
    [The robot _is a_ `CharacterBody2D`: it moves and collides like any body.], [The robot _has a_ battery and an interactor.],
    [A `Robot` can be used wherever a `CharacterBody2D` is expected.], [The parts are used only through the robot.],
    [Fixed when the class is written; one base class only.], [Parts can be combined freely, and replaced by others with the same methods.],
  )
  #v(0.4em)
  #note[Inheritance is appropriate when every instance of the subclass is a valid instance of the base class. Otherwise composition is preferred.]
]

#slide[In a composition the whole owns its parts][
  #side-by-side(
    ratios: (1.2fr, 1fr),
    align(center, graph(
      spacing: (1.6em, 4em),
      uml-class((1, 0), "Hud", name: <hud>),
      uml-class((1, 1), "Robot", name: <robot>),
      uml-class((0, 2), "Battery", name: <battery>),
      uml-class((1, 2), "Interactor", name: <interactor>),
      uml-class((2, 2), "StateMachine", name: <machine>),
      associates(<hud>, <robot>, label: event[robot], label-side: left),
      composes(<robot>, <battery>),
      composes(<robot>, <interactor>),
      composes(<robot>, <machine>),
    )),
    [
      #set text(size: 18pt)
      The filled diamond marks a composition: the parts are created with the robot and freed with it.

      #v(0.4em)
      The plain arrow marks an association: the HUD refers to the robot, which belongs to the level, and does not own it.

      #v(0.4em)
      #note[A child node is freed with its parent, but can be moved to another parent with `remove_child` and `add_child`.]
    ],
  )
]

#slide[Composition and association in C++ and in GDScript][
  #set text(size: 17pt)
  #table(
    columns: (auto, 1fr, 1fr),
    stroke: (x, y) => if y == 0 { (bottom: 1.5pt + colors.ink) } else { (bottom: 0.75pt + colors.rule) },
    inset: (x: 10pt, y: 11pt),
    table.header([], [*C++*], [*GDScript*]),
    [*Composition*], [member by value (`Battery battery;`) or `std::unique_ptr`], [object created by the owner and not shared (`battery`); child node of the scene],
    [*Association*], [pointer or reference to an object owned by someone else], [reference received from outside (`@export var robot`)],
    [*Freeing the parts*], [destructor of the owner], [last reference (`RefCounted`) or parent node (`Node`)],
  )
  #v(0.4em)
  #note[In GDScript every object variable holds a reference: whether it expresses a composition or an association depends on who creates the object and who else refers to it.]
]

#slide[Not every part needs to be a node][
  #side-by-side(
    ratios: (1.5fr, 1fr),
    alignment: top,
    code(demo + "/tests/battery.gd", parts: ("func _initialize",), highlight: ("Battery.new",), size: 11pt),
    [
      #set text(size: 18pt)
      `Battery` derives from `RefCounted`: it needs neither the scene tree nor the game loop.

      #v(0.4em)
      For the same reason it can be tested on its own, without loading any scene.

      #v(0.4em)
      #note[A part becomes a node when it must be drawn, collide, receive input or be configured in the editor, like `Interactor`.]
    ],
  )
]

#slide[A component is a node that provides one behaviour][
  #side-by-side(
    ratios: (1.5fr, 1fr),
    alignment: top,
    code(demo + "/robot/interactor.gd", parts: ("class_name", "@export var robot", "func _physics_process", "func interact"), highlight: ("extends Area2D", "@export var robot"), size: 13pt),
    [
      #set text(size: 18pt)
      `Interactor` finds the nearest object in range, highlights it and interacts with it when asked.

      #v(0.4em)
      The robot uses it through `interact()`, without knowing how objects are detected.

      #v(0.4em)
      #note[The same component works for any robot scene that contains it.]
    ],
  )
]

#slide[The whole delegates to its parts][
  #code(demo + "/robot/robot.gd", parts: ("func interact", "func power_off"), highlight: ("_interactor.",), size: 16pt)
  #v(0.5em)
  #set text(size: 18pt)
  - The robot offers `interact` and `power_off`; the work is done by its parts.
  - The states of the robot call these methods without knowing that an `Interactor` exists.
  #note[If the way objects are detected changes, only `Interactor` changes.]
]

#slide[Composition combines behaviours that a single base class cannot][
  #side-by-side(
    ratios: (1fr, 1.3fr),
    scene-tree(
      (level: 0, icon: "Area2D", name: "Shelf"),
      (level: 1, icon: "Sprite2D", name: "Sprite2D"),
      (level: 1, icon: "CollisionShape2D", name: "CollisionShape2D"),
      (level: 1, icon: "Label", name: "Prompt"),
      (level: 1, icon: "Sprite2D", name: "ParcelSprite"),
      (level: 1, icon: "Label", name: "ExpressMark"),
      (level: 1, icon: "StaticBody2D", name: "Body"),
      (level: 2, icon: "CollisionShape2D", name: "CollisionShape2D"),
    ),
    [
      #set text(size: 18pt)
      A shelf must be detected by the robot, like an area, and stop it, like a wall.

      #v(0.4em)
      `Shelf` derives from `Interactable`, which is an `Area2D`. A class cannot also derive from `StaticBody2D`.

      #v(0.4em)
      The child `Body`, a `StaticBody2D`, adds the collision with the robot.
    ],
  )
]

#slide[A node reaches its children through unique names][
  #code(demo + "/robot/robot.gd", parts: ("@onready",), highlight: ("%",), size: 16pt)
  #v(0.5em)
  #set text(size: 18pt)
  - `%Interactor` refers to the node of the same scene marked as unique: it keeps working if the node is moved inside the scene.
  - A node uses its own children and does not look for nodes outside its scene, as with `get_node("../..")`: the scene would only work in one place of the tree.
]

#slide[A component receives its collaborators from outside][
  #side-by-side(
    ratios: (1fr, 1fr),
    alignment: top,
    code(demo + "/ui/hud.gd", parts: ("@export var robot",), highlight: ("@export var robot",), size: 14pt),
    code(demo + "/level/warehouse.tscn", parts: ("[node name=\"Hud\"",), lang: "ini", highlight: ("robot = ",), size: 14pt),
  )
  #v(0.5em)
  #set text(size: 18pt)
  - The HUD does not search the tree for a robot: the level gives it one, set in the Inspector and saved in the scene.
  - This technique is called _dependency injection_. The HUD works with any robot it is given, and its dependencies are visible in the Inspector.
]

// ---------------------------------------------------------------- Signals ----

#section([Signals])

#slide[A signal announces that something has happened][
  #side-by-side(
    ratios: (1.4fr, 1fr),
    alignment: top,
    code(demo + "/robot/battery.gd", parts: ("signal charge_changed", "func drain"), highlight: ("signal", ".emit("), size: 14pt),
    [
      #set text(size: 18pt)
      `signal` declares a signal, with the types of its arguments.

      #v(0.4em)
      `emit` notifies every connected method, passing the arguments.

      #v(0.4em)
      #note[The battery does not know who is listening, nor whether anybody is.]
    ],
  )
]

#slide[Other objects connect their methods to the signal][
  #code(demo + "/ui/hud.gd", parts: ("func _ready", "func _on_battery_charge_changed"), highlight: (".connect(",), size: 14pt)
  #v(0.4em)
  #set text(size: 18pt)
  - `connect` takes the method to call; from then on every `emit` calls it.
  - By convention, the method that handles a signal is named `_on_` followed by the emitter and the signal: `_on_battery_charge_changed`.
]

#slide[`emit` calls the connected methods immediately][
  #side-by-side(
    ratios: (1.5fr, 1fr),
    alignment: top,
    code(demo + "/examples/signals.gd", parts: ("func _initialize", "func _on_battery_charge_changed", "func _on_battery_depleted"), highlight: ("battery.drain",), size: 12pt),
    code(demo + "/examples/signals.txt", lang: "text", label: "output", size: 12pt),
  )
  #v(0.3em)
  #note[The connected methods run one after the other, in the order of connection, and `emit` returns only when all of them have finished.]
]

#slide[Signals implement the Observer pattern][
  #side-by-side(
    ratios: (2fr, 1fr),
    align(center, graph(
      spacing: (5em, 2em),
      uml-class((0, 0), "Hud", members: ("_on_battery_charge_changed()",), name: <hud>),
      uml-class((0, 1), "Warehouse", members: ("_on_battery_depleted()",), name: <warehouse>),
      uml-class((1, 0.5), "Battery", members: ("signal charge_changed", "signal depleted"), name: <battery>),
      edge(<hud>, <battery>, "->", stroke: (paint: colors.ink, thickness: 1.3pt, dash: "dashed"), label: event[observes], label-side: left),
      edge(<warehouse>, <battery>, "->", stroke: (paint: colors.ink, thickness: 1.3pt, dash: "dashed"), label: event[observes], label-side: right),
    )),
    [
      #set text(size: 18pt)
      The battery is the _subject_; the HUD and the level are _observers_ that react to its changes.

      #v(0.4em)
      The subject depends on none of its observers: new observers can be added without changing `Battery`.

      #v(0.4em)
      #note[In C++ the same pattern requires a list of observers and an interface they implement; in GDScript signals provide both.]
    ],
  )
]

#slide[In C++ the subject keeps the list of its observers][
  #side-by-side(
    ratios: (1.2fr, 1fr),
    alignment: top,
    code(demo + "/cpp/signals.cpp", parts: ("using ChargeObserver", "void connect_charge_changed", "void drain"), lang: "cpp", highlight: ("for (const auto& observer",), size: 13pt),
    code(demo + "/cpp/signals.cpp", parts: ("private:",), lang: "cpp", highlight: ("std::vector",), size: 13pt),
  )
  #v(0.3em)
  #note[The program prints the same output as `signals.gd`. In GDScript `signal`, `connect` and `emit` replace the lists and the loops.]
]

#slide[Engine nodes have signals too][
  #code(demo + "/ui/main_menu.gd", parts: ("func _ready", "func _on_play_button_pressed", "func _on_quit_button_pressed"), highlight: (".pressed.connect(",), size: 15pt)
  #v(0.5em)
  #set text(size: 18pt)
  - `Button` emits `pressed`, `Area2D` emits `body_entered`, `Timer` emits `timeout`: the documentation of each class lists its signals.
  - They are connected in the same way as the signals declared in scripts.
]

#slide[Connections can also be made in the editor][
  #code(demo + "/level/warehouse.tscn", parts: ("[connection",), lang: "ini", size: 16pt)
  #v(0.5em)
  #set text(size: 18pt)
  - The connection is created in the Node panel, Signals tab, by selecting the switch and its `toggled` signal.
  - It is saved in the scene of the level, which contains both the switch and the door.
  #note[Neither `Switch` nor `Door` refers to the other: the level, their common ancestor, connects them.]
]

#slide[Calls go down the tree, signals go up][
  #side-by-side(
    ratios: (1.2fr, 1fr),
    align(center, graph(
      spacing: (2.5em, 3.4em),
      engine-class((1, 0), "Warehouse", name: <warehouse>),
      engine-class((0, 1), "Bay", name: <bay>),
      engine-class((1, 1), "Switch", name: <switch>),
      engine-class((2, 1), "Hud", name: <hud>),
      engine-class((1, 2), "Door", name: <door>),
      edge(<warehouse>, <hud>, "-|>", label: event[`show_progress()`], label-side: left),
      edge(<bay>, <warehouse>, "-|>", stroke: (paint: colors.ink, thickness: 1.3pt, dash: "dashed"), label: event[`delivered`], label-side: left),
      edge(<switch>, <door>, "-|>", stroke: (paint: colors.ink, thickness: 1.3pt, dash: "dashed"), label: event[`toggled`, connected by `Warehouse`], label-side: left),
    )),
    [
      #set text(size: 18pt)
      A node calls methods of its children, which it knows.

      #v(0.4em)
      A child does not know its parent: it emits a signal, and the parent connects to it.

      #v(0.4em)
      Siblings do not refer to each other: a common ancestor connects them.

      #v(0.4em)
      #note[Solid arrows are calls, dashed arrows are signals.]
    ],
  )
]

#slide[Signals report events, methods request actions][
  #set text(size: 18pt)
  #table(
    columns: (1fr, 1fr),
    stroke: (x, y) => if y == 0 { (bottom: 1.5pt + colors.ink) } else { (bottom: 0.75pt + colors.rule) },
    inset: (x: 12pt, y: 11pt),
    table.header([*Signals*, past tense], [*Methods*, imperative]),
    [`charge_changed`, `depleted`], [`drain`, `recharge`],
    [`delivered`], [`show_progress`, `show_message`],
    [`toggled`], [`set_open`],
    [`parcel_changed`], [`pick_up`, `hand_over`, `dock`],
  )
  #v(0.4em)
  #note[A method is called by whoever wants something to happen; a signal is emitted by whoever it happened to.]
]

#slide[Signals can carry data][
  #side-by-side(
    ratios: (0.85fr, 1.15fr),
    alignment: top,
    code(demo + "/interactables/bay/bay.gd", parts: ("signal delivered", "func _on_interact"), highlight: ("signal delivered", "delivered.emit("), size: 11pt),
    code(demo + "/level/warehouse.gd", parts: ("func _ready", "func _on_bay_delivered"), highlight: ("delivered.connect(", "func _on_bay_delivered"), size: 11pt),
  )
  #v(0.3em)
  #note[The handler has the same parameters as the signal. The level does not use the parcel: the leading underscore of `_parcel` marks an unused parameter.]
]

#slide[Following one delivery][
  #set text(size: 16pt)
  #table(
    columns: (auto, auto, auto, 1fr),
    stroke: (x, y) => if y == 0 { (bottom: 1.5pt + colors.ink) } else { (bottom: 0.75pt + colors.rule) },
    inset: (x: 10pt, y: 8pt),
    table.header([], [*From*], [*To*], [*Message*]),
    [1], [`RobotIdleState`], [`Robot`], [call `interact()`, when the interaction key is pressed],
    [2], [`Robot`], [`Interactor`], [call `interact()`],
    [3], [`Interactor`], [`Bay`], [call `interact(robot)`, which calls `_on_interact(robot)`],
    [4], [`Bay`], [`Robot`], [call `hand_over()`, which emits `parcel_changed`],
    [5], [`Robot`], [`Hud`], [signal `parcel_changed(null)`: the HUD shows "nothing"],
    [6], [`Bay`], [`Warehouse`], [signal `delivered(parcel, reward)`],
    [7], [`Warehouse`], [`Hud`], [call `show_progress(remaining, score)`],
  )
  #v(0.3em)
  #note[Calls go to objects the caller knows; signals reach objects the emitter does not know.]
]

#slide[Signals avoid polling][
  #set text(size: 19pt)
  #grid(
    columns: (1fr,),
    row-gutter: 16pt,
    card[*The HUD does not read the battery at every frame*: it is notified by `charge_changed` only when the charge changes.],
    card[*Polling is appropriate when the value changes continuously*: `Interactor` looks for the nearest object at every physics step, because the robot keeps moving.],
  )
]

#slide[Rules for using signals][
  #set text(size: 18pt)
  #grid(
    columns: (1fr,),
    row-gutter: 14pt,
    card[*A connection ends when either object is freed*: there is no need to disconnect before freeing a node.],
    card[*The connection is made by whoever knows both objects*: the observer itself, as the HUD does with the robot it was given, or a common ancestor, as the level does.],
    card[*Global objects (autoloads) are not needed* for nodes of the same scene to communicate, and they make the dependencies invisible.],
  )
]

#slide[Next lesson: the State pattern][
  #set text(size: 20pt)
  #grid(
    columns: (1fr,),
    row-gutter: 14pt,
    [Behaviour that depends on the current state: the door and the robot.],
    [State machines, the State pattern and its implementation with nodes.],
  )
]
