// Lesson 1: the game engine, the editor, nodes, scenes and scripts.
#import "theme.typ": *

#let demo = "/demos/courier"

#show: presentation.with(number: 1, title: "The game engine")

#cover(
  number: 1,
  title: [The game engine],
  subtitle: [Game loop, editor, nodes and scenes],
)

#slide[Godot is an open-source game engine written in C++][
  #side-by-side(
    ratios: (1fr, 1fr),
    alignment: top,
    [
      #set text(size: 20pt)
      - MIT license, free to use for commercial projects too.
      - Distributed as a single executable for Windows, macOS and Linux, with no installation.
      - Games are built from the classes provided by the engine.
    ],
    [
      #set text(size: 20pt)
      - The main language is GDScript, which supports classes, inheritance and virtual methods.
      - Static typing is optional in GDScript and required in this course.
    ],
  )
]

#slide[The examples come from Courier, a game developed during the lessons][
  #side-by-side(
    ratios: (1.6fr, 1fr),
    screenshot("game-warehouse"),
    [
      #set text(size: 19pt)
      A battery-powered robot delivers the parcels on the shelves to the bays with the matching letter.

      #v(0.4em)
      Moving consumes the battery, and chargers restore it.

      #v(0.4em)
      #note[The project is in the `demos/courier` folder of the course repository.]
    ],
  )
]

// ------------------------------------------------------------ Game loop ----

#section([The game loop])

#slide[A game redraws the whole scene many times per second][
  #let frame-box(n, x) = block(width: 100%, {
    box(
      width: 100%,
      height: 1.5in,
      fill: colors.panel,
      radius: 4pt,
      place(left + horizon, dx: x, sprite(demo + "/robot/robot.png", scale: 5)),
    )
    v(0.3em)
    align(center, text(size: 15pt, fill: colors.muted)[frame #n])
  })
  #grid(
    columns: (1fr, 1fr, 1fr),
    column-gutter: 14pt,
    frame-box(1, 20pt), frame-box(2, 95pt), frame-box(3, 170pt),
  )
  #v(0.6em)
  #note[Between one frame and the next, the positions of the objects are updated. At 60 frames per second each frame lasts about 16 ms.]
]

#slide[Each frame has three phases: input, update and drawing][
  #align(center, graph(
    spacing: (5em, 3em),
    node((0, 0), text(weight: "semibold")[Read the input], name: <input>, shape: rect, corner-radius: 10pt, inset: 14pt, fill: colors.panel, stroke: 1.5pt + colors.ink),
    node((2, 0), text(weight: "semibold")[Update the game], name: <update>, shape: rect, corner-radius: 10pt, inset: 14pt, fill: colors.panel, stroke: 1.5pt + colors.ink),
    node((1, 1.2), text(weight: "semibold")[Draw], name: <draw>, shape: rect, corner-radius: 10pt, inset: 14pt, fill: colors.panel, stroke: 1.5pt + colors.ink),
    edge(<input>, <update>, "-|>", event[keys, mouse], label-side: left),
    edge(<update>, <draw>, "-|>", event[positions, animations], label-side: left),
    edge(<draw>, <input>, "-|>", event[next frame], label-side: left),
  ))
  #v(0.5em)
  #align(center, note[This cycle, called the _game loop_, is implemented inside Godot and is not written by the programmer.])
]

#slide[The engine calls the methods defined in the scripts][
  #align(center, graph(
    spacing: (7em, 1em),
    node((0, 0), text(weight: "semibold")[Engine], name: <engine>, shape: rect, corner-radius: 6pt, inset: 12pt, fill: colors.panel, stroke: 1.5pt + colors.ink),
    node((2, -0.5), raw("_ready()"), name: <ready>, shape: rect, inset: 8pt, stroke: 1pt + colors.rule),
    node((2, 0.5), raw("_physics_process(delta)"), name: <physics>, shape: rect, inset: 8pt, stroke: 1pt + colors.rule),
    edge(<engine>, <ready>, "-|>", event[once, at startup], label-side: left),
    edge(<engine>, <physics>, "-|>", event[at every physics step], label-side: right),
  ))
  #v(0.3em)
  #code(demo + "/level/sweeper.gd", parts: ("extends", "func _ready", "func _physics_process"), highlight: ("func _ready", "func _physics_process"), size: 13pt)
  #v(0.2em)
  #note[The program has no `main`: the engine decides when to run the code of the script. This scheme is called _inversion of control_.]
]

#slide[`_process` and `_physics_process` run at different rates][
  #set text(size: 18pt)
  #table(
    columns: (auto, 1fr, 1fr),
    stroke: (x, y) => if y == 0 { (bottom: 1.5pt + colors.ink) } else { (bottom: 0.75pt + colors.rule) },
    inset: (x: 12pt, y: 12pt),
    table.header([], [`_process(delta)`], [`_physics_process(delta)`]),
    [*Called*], [once per drawn frame], [once per physics step],
    [*Rate*], [variable, depends on the hardware], [fixed, 60 times per second by default],
    [*Used for*], [animations, interface], [movement and collisions of bodies],
  )
  #v(0.5em)
  #note[The sweeper is a physics body that the robot collides with, so it moves in `_physics_process`.]
]

#slide[`_ready` and `_physics_process` are virtual methods of `Node`][
  #side-by-side(
    ratios: (1fr, 1fr),
    align(center, graph(
      spacing: (2em, 3em),
      uml-class((0, 0), "Node", members: ("_ready()", "_physics_process(delta: float)"), color: colors.ink, name: <node>),
      uml-class((0, 1), "AnimatableBody2D", color: colors.ink, name: <body>),
      uml-class((0, 2), "Sweeper", members: ("_ready()", "_physics_process(delta: float)"), color: colors.ink, name: <sweeper>),
      edge(<body>, <node>, "-|>", stroke: (paint: colors.ink, thickness: 1.3pt, dash: "dashed"), event[through other classes], label-side: right),
      inherits(<sweeper>, <body>),
    )),
    [
      `Node` defines `_ready` and `_physics_process` as empty virtual methods, which the script overrides.

      #v(0.4em)
      The engine calls them through references of type `Node`. Thanks to dynamic binding, the version of the actual class of the node is executed.

      #v(0.4em)
      #note[In C++ the same result is obtained with `virtual` methods called through a pointer to `Node`.]
    ],
  )
]

#slide[The `delta` parameter is the time elapsed since the previous step][
  #code(demo + "/level/sweeper.gd", parts: ("@export_range(0.0, 200.0", "func _physics_process"), highlight: ("delta",))
  #v(0.4em)
  #note[Multiplying the speed by `delta` (in seconds), the sweeper always covers 30 pixels per second, whatever the rate: half a pixel per step at 60 steps per second, one pixel per step at 30.]
]

// --------------------------------------------------------------- Editor ----

#section([The editor])

#slide[The four main areas of the editor][
  #side-by-side(
    ratios: (2.8fr, 1fr),
    screenshot("editor-warehouse", areas: ("SceneTreeDock", "FileSystemDock", "MainScreen", "InspectorDock")),
    {
      set text(size: 17pt)
      legend(
        [*Scene*, with the node tree of the open scene],
        [*FileSystem*, with the files of the project],
        [*Main view*, in 2D, 3D or Script mode],
        [*Inspector*, with the properties of the selected node],
      )
    },
  )
]

#slide[The paths of the project files start with `res://`][
  #side-by-side(
    ratios: (auto, 1fr),
    crop("editor-warehouse-large", "FileSystemDock", height: 4in),
    [
      #set text(size: 19pt)
      `res://` is the project folder, the one that contains `project.godot`.

      #v(0.5em)
      #block(fill: colors.panel, radius: 6pt, inset: 14pt, {
        set text(font: mono, size: 15pt)
        [res:\/\/level\/warehouse.tscn #h(1fr) #text(font: sans, fill: colors.muted)[a scene]\
        res:\/\/level\/sweeper.gd #h(1fr) #text(font: sans, fill: colors.muted)[a script]\
        res:\/\/level\/sweeper.png #h(1fr) #text(font: sans, fill: colors.muted)[an image]]
      })

      #v(0.5em)
      #note[The `.godot` folder is generated by the editor and is not part of the sources of the project.]
    ],
  )
]

// ------------------------------------------------------- Nodes and scenes ----

#section([Nodes and scenes])

#let engine-class(pos, name, members: (), ..args) = uml-class(pos, name, members: members, color: colors.ink, ..args)

#slide[Node types are classes organized in a hierarchy][
  #align(center, graph(
    spacing: (1.6em, 2.6em),
    engine-class((0, 0), "Object", name: <object>),
    engine-class((1, 0), "Node", members: ("name", "get_children()"), name: <node>),
    engine-class((2, 0), "CanvasItem", members: ("visible", "modulate"), name: <canvas>),
    engine-class((3, 0), "Node2D", members: ("position", "rotation"), name: <node2d>),
    engine-class((1.7, 1), "Sprite2D", members: ("texture",), name: <sprite>),
    engine-class((3.2, 1), "CharacterBody2D", members: ("velocity", "move_and_slide()"), name: <character>),
    engine-class((4.8, 1), "AnimatableBody2D", members: ("sync_to_physics",), name: <animatable>),
    inherits(<node>, <object>),
    inherits(<canvas>, <node>),
    inherits(<node2d>, <canvas>),
    inherits(<sprite>, <node2d>),
    edge(<character>, <node2d>, "-|>", stroke: (paint: colors.ink, thickness: 1.3pt, dash: "dashed")),
    edge(<animatable>, <node2d>, "-|>", stroke: (paint: colors.ink, thickness: 1.3pt, dash: "dashed")),
  ))
  #v(0.5em)
  #note[The dashed arrows omit the intermediate classes `CollisionObject2D`, `PhysicsBody2D` and, for `AnimatableBody2D`, `StaticBody2D`. The Godot documentation shows the full hierarchy of every class.]
]

#slide[The Inspector groups the properties by class][
  #side-by-side(
    ratios: (auto, 1fr),
    crop("editor-sweeper-large", (1437, 285, 402, 711), height: 4.6in),
    [
      #set text(size: 19pt)
      The selected node is an `AnimatableBody2D` with the `Sweeper` script.

      #v(0.5em)
      The groups of properties follow the hierarchy, from the script up to `Node`.

      #v(0.5em)
      #note[For example, Sync to Physics is defined in `AnimatableBody2D`, and Disable Mode in `CollisionObject2D`.]
    ],
  )
]

#slide[The node tree follows the Composite pattern][
  #side-by-side(
    ratios: (1fr, 1.2fr),
    align(center, graph(
      spacing: (2em, 2em),
      engine-class((0, 0), "Node", members: ("get_parent(): Node", "get_children(): Array[Node]", "add_child(node: Node)", "queue_free()"), name: <node>),
      edge(<node>, <node>, "-|>", bend: 130deg, loop-angle: 0deg, event[children, 0..\*], label-side: left),
    )),
    [
      #set text(size: 19pt)
      A node can have any number of children, which are nodes in turn.

      #v(0.4em)
      - When a `Node2D` moves, its children move with it.
      - `queue_free` deletes the node together with its children.
      - The engine calls `_physics_process` on every node of the tree that defines it.
    ],
  )
]

#slide[A scene is a tree of nodes saved in a `.tscn` file][
  #side-by-side(
    ratios: (auto, 1fr),
    crop("editor-sweeper-large", (15, 185, 402, 105), width: 3.4in),
    code(demo + "/level/sweeper.tscn", lang: "ini", highlight: ("[node",), size: 14pt),
  )
  #v(0.5em)
  #note[The format is textual. `.tscn` files are edited with the editor, but reading them helps to understand how a scene is made.]
]

#slide[A scene can be instantiated many times in another scene][
  #side-by-side(
    ratios: (auto, 1fr),
    crop("editor-warehouse-large", (15, 170, 402, 345), height: 4in),
    [
      #set text(size: 19pt)
      The warehouse contains eight instances of `shelf.tscn`, from `Shelf1` to `Shelf8`.

      #v(0.4em)
      Each instance has its own position, kind of parcel and destination.

      #v(0.4em)
      #note[In the Scene panel, instances are marked by the clapperboard icon.]
    ],
  )
]

#slide[Scenes and instances resemble classes and objects][
  #set text(size: 18pt)
  #table(
    columns: (1fr, 1fr),
    stroke: (x, y) => if y == 0 { (bottom: 1.5pt + colors.ink) } else { (bottom: 0.75pt + colors.rule) },
    inset: (x: 12pt, y: 12pt),
    table.header([*Scene and instances*], [*Class and objects*]),
    [A scene defines which nodes exist and the initial values of their properties.], [A class defines the attributes and their initial values.],
    [Any number of instances can be created from a scene.], [Any number of objects can be created from a class.],
    [Each instance has its own values: for example, each shelf holds its own kind of parcel.], [Each object has its own state.],
  )
]

#slide[The differences between scenes and classes][
  #set text(size: 19pt)
  #grid(
    columns: (1fr,),
    row-gutter: 16pt,
    block(inset: 16pt, radius: 6pt, fill: colors.panel, width: 100%)[
      *A scene contains no methods.* The behaviour is defined by the scripts attached to the nodes.
    ],
    block(inset: 16pt, radius: 6pt, fill: colors.panel, width: 100%)[
      *A scene can contain instances of other scenes*, as an object can contain other objects.
    ],
    block(inset: 16pt, radius: 6pt, fill: colors.panel, width: 100%)[
      *A scene can inherit from another scene.* Shelves, bays and chargers are scenes inherited from the same base scene; scene inheritance is covered later.
    ],
  )
]

// --------------------------------------------------------------- Scripts ----

#section([Scripts])

#slide[Scripts are attached to nodes][
  #align(center, screenshot("editor-script", width: 70%))
  #v(0.2em)
  #align(center, note[The `sweeper.gd` script is attached to the `Sweeper` node through the Script property, at the bottom of the Inspector.])
]

#slide[A script extends the class of the node it is attached to][
  #side-by-side(
    ratios: (1.3fr, 1fr),
    code(demo + "/level/sweeper.gd", parts: ("class_name",), highlight: ("extends AnimatableBody2D",)),
    align(center, graph(
      spacing: (2em, 2.6em),
      engine-class((0, 0), "AnimatableBody2D", members: ("sync_to_physics",), name: <body>),
      engine-class((0, 1), "Sweeper", members: ("speed", "direction", "distance", "_ready()", "_physics_process(delta: float)"), name: <sweeper>),
      inherits(<sweeper>, <body>),
    )),
  )
  #v(0.4em)
  #note[`class_name` gives the class a name, which can then be used as a type in other scripts.]
]

#slide[Variables marked with `@export` can be edited in the Inspector][
  #side-by-side(
    ratios: (2.3fr, 1fr),
    code(demo + "/level/sweeper.gd", parts: ("@export_range(0.0, 200.0",), highlight: ("@export",), size: 13pt),
    crop("editor-sweeper-large", (1437, 285, 402, 240), width: 3.4in),
  )
  #v(0.5em)
  #note[The value written in the script is the default, which can be changed for every instance.]
]

#slide[The scene file stores only the changed values][
  #side-by-side(
    ratios: (1.4fr, 1fr),
    code(demo + "/level/warehouse.tscn", parts: ("[node name=\"Sweeper\"",), lang: "ini", highlight: ("distance",), size: 16pt),
    crop("editor-warehouse-large", (1437, 285, 402, 240), width: 3.8in),
  )
  #v(0.5em)
  #note[In the warehouse the aisle of the sweeper is 208 pixels long instead of the default 128, and the Inspector shows the revert icon next to it. Speed and direction keep their default values and are not saved.]
]

#slide[Next lesson: GDScript for C++ programmers][
  #set text(size: 20pt)
  #grid(
    columns: (1fr,),
    row-gutter: 14pt,
    [Classes, inheritance and abstract classes in GDScript, compared with C++.],
    [Static typing, memory management, `@export` and `@onready`.],
  )
]
