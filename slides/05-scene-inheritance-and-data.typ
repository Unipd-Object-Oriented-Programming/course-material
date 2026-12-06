// Lesson 5: inherited scenes, the Template Method pattern, resources and the
// Type Object pattern.
#import "theme.typ": *

#let demo = "/demos/courier"

#show: presentation.with(number: 5, title: "Scene inheritance and data")

#cover(
  number: 5,
  title: [Scene inheritance and data],
  subtitle: [Inherited scenes, Template Method, resources as types],
)

#let card(body) = block(inset: 16pt, radius: 6pt, fill: colors.panel, width: 100%, body)
#let rule-table(columns, inset: (x: 12pt, y: 11pt), ..cells) = table(
  columns: columns,
  stroke: (x, y) => if y == 0 { (bottom: 1.5pt + colors.ink) } else { (bottom: 0.75pt + colors.rule) },
  inset: inset,
  ..cells,
)
// Colour of the warehouse floor, behind the sprites.
#let floor = rgb("#9AA3B2")
#let file-box(pos, name, ..args) = uml-class(pos, name, color: colors.ink, ..args)

// Values of a .tres file, read from the project: a dictionary from property
// names to their textual values.
#let tres(path) = {
  let values = (:)
  for line in read(path).split("\n") {
    if line.contains(" = ") and not line.starts-with("[") and not line.starts-with("script") {
      let (key, value) = line.split(" = ")
      values.insert(key, value.trim("\""))
    }
  }
  values
}
#let swatch(value) = {
  let (r, g, b, a) = value.trim("Color(", at: start).trim(")", at: end).split(", ").map(float)
  box(width: 1.1em, height: 1.1em, radius: 3pt, baseline: 20%, fill: rgb(int(r * 255), int(g * 255), int(b * 255)))
}

// --------------------------------------------------------- Inherited scenes ----

#section([Inherited scenes])

#slide[Four objects with the same structure][
  #set text(size: 18pt)
  #grid(
    columns: (1fr,) * 4,
    column-gutter: 16pt,
    align: center,
    ..(("shelf", "Shelf"), ("bay", "Bay"), ("charger", "Charger"), ("switch", "Switch")).map(((folder, name)) => [
      #box(fill: floor, inset: 10pt, radius: 4pt, box(clip: true, width: 16pt * 5, height: 16pt * 5,
        image(demo + "/interactables/" + folder + "/" + folder + ".png", height: 16pt * 5, scaling: "pixelated")))
      #v(-0.2em)
      #cls(name)
    ]),
  )
  #v(0.6em)
  - Each one is an area that the robot detects when it comes close, with a sprite, a shape and the prompt "E".
  - Each one reacts to `interact(robot)`, in its own way.
  #note[The common nodes are defined once, in a base scene; each object is a scene inherited from it.]
]

#slide[The base scene contains the common nodes][
  #side-by-side(
    ratios: (1fr, 1.3fr),
    scene-tree(
      (level: 0, icon: "Area2D", name: "Interactable"),
      (level: 1, icon: "Sprite2D", name: "Sprite2D"),
      (level: 1, icon: "CollisionShape2D", name: "CollisionShape2D"),
      (level: 1, icon: "Label", name: "Prompt"),
    ),
    [
      #set text(size: 18pt)
      The root is an `Area2D` on the _interactables_ collision layer, the only layer the robot's `Interactor` detects.

      #v(0.4em)
      `Sprite2D` has no texture and `Prompt` is hidden. The inherited scenes set the texture, and the scripts show the prompt when needed.

      #v(0.4em)
      #note[The base scene has no script, because `Interactable` is abstract and Godot does not attach an abstract script to a node.]
    ],
  )
]

#slide[An inherited scene starts from the base scene][
  #side-by-side(
    ratios: (1fr, 1.15fr),
    align(center, crop("editor-shelf-large", (15, 185, 402, 285), width: 11cm)),
    [
      #set text(size: 18pt)
      _Scene › New Inherited Scene_ creates a scene that contains the base scene.

      #v(0.4em)
      The Scene dock shows the inherited nodes in yellow. `ParcelSprite`, `ExpressMark` and `Body` belong to the shelf only.

      #v(0.4em)
      #note[Inherited nodes can be modified, but not removed or renamed.]
    ],
  )
]

#slide[The file of an inherited scene stores the differences][
  #code(demo + "/interactables/shelf/shelf.tscn", parts: ("[node name=\"Shelf\"", "[node name=\"Sprite2D\"", "[node name=\"ParcelSprite\""), lang: "ini", highlight: ("instance=", "texture = ExtResource(\"3\")"), size: 14pt)
  #v(0.4em)
  #set text(size: 18pt)
  - `instance=` names the base scene; the nodes that exist there appear only with the properties that change.
  - A change to the base scene, such as a different collision layer, reaches every inherited scene.
]

#slide[Changes made by the inherited scenes][
  #set text(size: 18pt)
  #rule-table(
    (auto, 1fr, 1fr),
    table.header([*Scene*], [*Changes to inherited nodes*], [*New nodes*]),
    [`shelf.tscn`], [texture], [`ParcelSprite`, `ExpressMark`, `Body`],
    [`bay.tscn`], [texture], [`Label` with the name of the bay],
    [`charger.tscn`], [texture], [none],
    [`switch.tscn`], [texture with two frames], [none],
  )
  #v(0.4em)
  #note[Every scene also sets its own script on the root.]
]

#slide[Scenes and scripts inherit separately][
  #side-by-side(
    ratios: (1.4fr, 1fr),
    align(center, graph(
      spacing: (4.5em, 3.6em),
      file-box((0, 0), "interactable.tscn", name: <base-scene>),
      file-box((1, 0), "interactable.gd", name: <base-script>),
      file-box((0, 1), "shelf.tscn", name: <scene>),
      file-box((1, 1), "shelf.gd", name: <script>),
      inherits(<scene>, <base-scene>, label: event[inherited scene], label-side: left),
      inherits(<script>, <base-script>, label: event[`extends`], label-side: right),
      associates(<scene>, <script>, label: event[script of the root], label-side: right),
    )),
    [
      #set text(size: 18pt)
      An inherited scene receives the nodes of the base scene. A class that extends another receives its attributes and methods.

      #v(0.4em)
      The shelf uses both mechanisms. Its scene inherits the nodes of `interactable.tscn`, and its class extends `Interactable`.

      #v(0.4em)
      #note[A scene can inherit a scene without extending its script, and a script can be extended without any base scene.]
    ],
  )
]

// ---------------------------------------------------------- Template Method ----

#section([The Template Method pattern])

#slide[Every object is used in the same way][
  #code(demo + "/interactables/interactable.gd", parts: ("@abstract", "func interact", "func can_interact", "func set_highlighted", "@abstract func _on_interact"), highlight: ("func interact", "can_interact(robot)", "_on_interact(robot)"), size: 13pt)
  #v(0.2em)
  #note[`interact` is written once. It asks whether the interaction is possible, then performs it; both steps are left to the subclasses.]
]

#slide[The Template Method pattern][
  #side-by-side(
    ratios: (1.5fr, 1fr),
    align(center, graph(
      spacing: (0.8em, 3.4em),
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
    [
      #set text(size: 18pt)
      `interact` is called the _template method_. The subclasses do not override it.

      #v(0.4em)
      `can_interact` and `_on_interact` are the steps that each subclass provides.

      #v(0.4em)
      #note[_"Define the skeleton of an algorithm in an operation, deferring some steps to subclasses."_ (Gamma, Helm, Johnson, Vlissides, _Design Patterns_)]
    ],
  )
]

#slide[A step can be optional or required][
  #set text(size: 18pt)
  #rule-table(
    (auto, 1fr, 1fr),
    table.header([], [*`can_interact`*], [*`_on_interact`*]),
    [*In `Interactable`*], [returns `true`], [`@abstract`, without a body],
    [*In a subclass*], [overridden only if the interaction has conditions], [always implemented],
    [*If a subclass omits it*], [the default applies], [the script does not compile],
  )
  #v(0.4em)
  #note[A step with a default is called a _hook_. The parser reports a missing abstract method: the class "must implement" it "or be marked as `@abstract`".]
]

#slide[Each object implements the steps it needs][
  #side-by-side(
    ratios: (1fr, 1fr),
    alignment: top,
    code(demo + "/interactables/charger/charger.gd", parts: ("func can_interact", "func _on_interact"), highlight: ("func can_interact", "func _on_interact"), size: 12.5pt),
    code(demo + "/interactables/switch/switch.gd", parts: ("signal toggled", "func _on_interact"), highlight: ("func _on_interact",), size: 12.5pt),
  )
  #v(0.3em)
  #note[The charger accepts a robot that is not docked yet and needs charge. The switch is always available, so it keeps the default `can_interact`.]
]

#slide[Conditions and effects of the four objects][
  #set text(size: 17pt)
  #rule-table(
    (auto, 1fr, 1fr),
    inset: (x: 10pt, y: 10pt),
    table.header([*Class*], [*`can_interact(robot)`*], [*`_on_interact(robot)`*]),
    [#cls("Shelf")], [it holds a parcel and the robot carries none], [the robot picks up the parcel],
    [#cls("Bay")], [the robot carries a parcel for this bay], [the robot hands it over; `delivered` is emitted],
    [#cls("Charger")], [the robot is not docked and its battery is not full], [the robot docks],
    [#cls("Switch")], [always (default)], [the lever changes position; `toggled` is emitted],
  )
]

#slide[The interactor does not know the concrete objects][
  #code(demo + "/robot/interactor.gd", parts: ("func interact", "func _find_nearest"), highlight: ("can_interact(robot)", "_target.interact(robot)"), size: 12.5pt)
  #v(0.2em)
  #note[`Interactor` treats every object as an `Interactable`. It highlights only the objects whose `can_interact` returns true.]
]

#slide[Adding a kind of object][
  #set text(size: 18pt)
  + Create a scene inherited from `interactable.tscn` and set its texture.
  + Attach a script that extends `Interactable` and implements `_on_interact`, and `can_interact` if needed.
  + Place instances of the scene in the level.
  #v(0.4em)
  #card[`Interactor`, `Robot` and the other objects are not modified, because they refer only to `Interactable`.]
]

// ------------------------------------------------- Configuring in the editor ----

#section([Configuring scenes in the editor])

#slide[Each instance has its own values][
  #side-by-side(
    ratios: (1fr, 1.1fr),
    align(center, crop("editor-shelves-large", (1437, 170, 402, 350), width: 11cm)),
    [
      #set text(size: 18pt)
      The shelves of the level are instances of the same scene. Their exported properties are set one by one in the Inspector.

      #v(0.4em)
      The revert arrow marks the values that differ from those of the scene. This shelf holds an express parcel for bay B.

      #v(0.4em)
      #note[The level file stores only these differences, as an inherited scene does.]
    ],
  )
]

#slide[Exported properties configure the shelf][
  #code(demo + "/interactables/shelf/shelf.gd", parts: ("@tool", "@export var parcel_type", "func _ready"), highlight: ("@export", "@tool"), size: 12pt)
]

#slide[A `@tool` script also runs in the editor][
  #side-by-side(
    ratios: (1.2fr, 1fr),
    align(center, crop("editor-shelves-large", (700, 420, 440, 280), width: 13cm)),
    [
      #set text(size: 18pt)
      With `@tool` the setters and `_ready` also run while the level is edited. Each shelf shows the colour of its parcel, and the selected one shows the express mark.

      #v(0.4em)
      `Engine.is_editor_hint()` returns true in the editor. In that case `_ready` returns before creating the parcel.
    ],
  )
]

#slide[Setters run before the node is ready][
  #code(demo + "/interactables/shelf/shelf.gd", parts: ("func _update_appearance",), highlight: ("is_node_ready()",), size: 15pt)
  #v(0.4em)
  #set text(size: 18pt)
  - When a scene is loaded, the values saved in the file are assigned before the children are added, so `_parcel_sprite` is still null.
  - The setter does nothing until the node is ready; `_ready` then updates the appearance once.
]

// ----------------------------------------------------- Data as resources ----

#section([Resources as types])

#slide[Kinds of parcel differ only in their values][
  #let kinds = ("standard", "fragile", "heavy").map(k => tres(demo + "/parcels/types/" + k + ".tres"))
  #set text(size: 18pt)
  #rule-table(
    (1fr, auto, auto, auto, auto),
    table.header([*Kind*], [*Colour*], [*Speed factor*], [*Drain factor*], [*Reward*]),
    ..kinds.map(k => (k.display_name, swatch(k.color), k.speed_factor, k.drain_factor, k.reward)).flatten(),
  )
  #v(0.4em)
  #note[A heavy parcel halves the speed of the robot and doubles the consumption of its battery. All kinds are handled by the same code, with different values.]
]

#slide[A resource class declares the data][
  #side-by-side(
    ratios: (1.5fr, 1fr),
    alignment: top,
    code(demo + "/parcels/parcel_type.gd", parts: ("class_name", "@export var display_name"), highlight: ("extends Resource",), size: 14pt),
    [
      #set text(size: 18pt)
      `ParcelType` extends `Resource`, the base class of objects that hold data and can be saved to a file.

      #v(0.4em)
      Its exported properties are edited in the Inspector, like those of a node.
    ],
  )
]

#slide[Each kind is a `.tres` file][
  #side-by-side(
    ratios: (1.2fr, 1fr),
    alignment: top,
    code(demo + "/parcels/types/heavy.tres", parts: ("[resource]",), lang: "ini", size: 14pt),
    [
      #set text(size: 18pt)
      _FileSystem › New › Resource_, then `ParcelType`, creates a new kind of parcel; its values are set in the Inspector.

      #v(0.4em)
      A shelf refers to one of these files through `parcel_type`.

      #v(0.4em)
      #note[Adding a kind of parcel requires no code.]
    ],
  )
]

#slide[A resource is loaded once and shared][
  #set text(size: 18pt)
  #grid(
    columns: (1fr,),
    row-gutter: 14pt,
    card[*Every parcel of a kind refers to the same `ParcelType` object.* Loading the same path again returns the object already in memory.],
    card[*Changing a property at run time changes it for all the parcels of that kind.* A copy made with `duplicate()` can be changed on its own.],
    card[*A resource set to _Local to Scene_* is duplicated for each instance of the scene that uses it, as the fill style of the HUD is.],
  )
]

#slide[The Type Object pattern][
  #side-by-side(
    ratios: (1.3fr, 1fr),
    align(center, graph(
      spacing: (4em, 3em),
      uml-class((0, 0), "Parcel", members: ("get_type()", "get_destination()", "get_reward(seconds)"), name: <parcel>),
      uml-class((1.3, 0), "ParcelType", members: ("display_name", "color", "speed_factor", "drain_factor", "reward"), name: <type>),
      associates(<parcel>, <type>, label: event[type], label-side: left),
    )),
    [
      #set text(size: 18pt)
      Each parcel refers to an object that describes its kind, instead of belonging to a subclass for that kind.

      #v(0.4em)
      #note[_"Allow the flexible creation of new 'classes' by creating a single class, each instance of which represents a different type of object."_ (Robert Nystrom, _Game Programming Patterns_)]
    ],
  )
]

#slide[The robot reads the type of the parcel][
  #code(demo + "/robot/robot.gd", parts: ("func move",), highlight: ("get_type().",), size: 14pt)
  #v(0.4em)
  #set text(size: 18pt)
  - The robot reads the speed and consumption factors from the type of the parcel, without checking which kind it is.
  - A new kind with different factors works without changing `Robot`.
]

#slide[Comparison of `ExpressParcel` and `ParcelType`][
  #set text(size: 17pt)
  #rule-table(
    (auto, 1fr, 1fr),
    table.header([], [#cls("ExpressParcel")], [#cls("ParcelType")]),
    [*What varies*], [the computation of the reward, with a bonus within the deadline], [speed, consumption, reward and colour],
    [*Mechanism*], [subclass that overrides `get_reward` and `describe`], [object referred to by every parcel],
    [*Adding a variant*], [a new class], [a new `.tres` file],
  )
  #v(0.4em)
  #note[The two mechanisms can be used together. A shelf can hold an express parcel of any kind, and no class is needed for each combination.]
]

#slide[The shelf creates the parcel][
  #code(demo + "/interactables/shelf/shelf.gd", parts: ("func _ready",), highlight: ("ExpressParcel.new(parcel_type", "Parcel.new(parcel_type"), size: 15pt)
  #v(0.4em)
  #set text(size: 18pt)
  - The class of the parcel depends on the deadline; its kind is the resource set in the Inspector.
  - The three kinds and the two classes give six combinations, implemented with two classes and three files.
]

#slide[Summary of the mechanisms][
  #set text(size: 18pt)
  #grid(
    columns: (1fr,),
    row-gutter: 14pt,
    card[*Inherited scene*: objects that share part of their nodes.],
    card[*Script inheritance and Template Method*: objects that are used in the same way and differ in some steps.],
    card[*Resource*: variants that differ only in their values.],
  )
]

#slide[Next lesson: designing with states][
  #set text(size: 20pt)
  #grid(
    columns: (1fr,),
    row-gutter: 14pt,
    [Charging and the depleted battery: designing states and transitions.],
    [What is a state and what is data: carrying a parcel.],
  )
]
