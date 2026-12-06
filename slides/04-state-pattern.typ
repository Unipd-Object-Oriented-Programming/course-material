// Lesson 4: state machines, the State pattern and its implementation with nodes.
#import "theme.typ": *

#let demo = "/demos/courier"

#show: presentation.with(number: 4, title: "The State pattern")

#cover(
  number: 4,
  title: [The State pattern],
  subtitle: [State machines, `enum` and `match`, states as objects],
)

#let card(body) = block(inset: 16pt, radius: 6pt, fill: colors.panel, width: 100%, body)
#let rule-table(columns, inset: (x: 12pt, y: 11pt), ..cells) = table(
  columns: columns,
  stroke: (x, y) => if y == 0 { (bottom: 1.5pt + colors.ink) } else { (bottom: 0.75pt + colors.rule) },
  inset: inset,
  ..cells,
)

// State diagram of the door.
#let door-diagram = graph(
  spacing: (9em, 4.5em),
  initial((-0.6, 0), name: <start>),
  state((0, 0), [Closed], name: <closed>),
  state((1, 0), [Opening], name: <opening>),
  state((2, 0), [Open], name: <open>),
  state((1, 1), [Closing], name: <closing>),
  transition(<start>, <closed>),
  transition(<closed>, <opening>, label: event[`set_open(true)`], label-side: left),
  transition(<opening>, <open>, label: event[fully open], label-side: left),
  transition(<open>, <closing>, label: event[`set_open(false)`], label-side: left, label-pos: 0.3),
  transition(<closing>, <closed>, label: event[fully closed], label-side: left, label-pos: 0.7),
  transition(<opening>, <closing>, bend: 25deg, label: event[`set_open(false)`], label-side: left),
  transition(<closing>, <opening>, bend: 25deg, label: event[`set_open(true)`], label-side: left),
)

// State diagram of the robot; `labels` gives the text of each transition.
#let robot-diagram(labels) = graph(
  spacing: (13em, 7.5em),
  initial((-0.4, 0), name: <start>),
  state((0, 0), [Idle], name: <idle>),
  state((1, 0), [Move], name: <move>),
  state((0, 1), [Charge], name: <charge>),
  state((1, 1), [Depleted], name: <depleted>),
  transition(<start>, <idle>),
  transition(<idle>, <move>, bend: 15deg, label: labels.idle-move, label-side: left),
  transition(<move>, <idle>, bend: 15deg, label: labels.move-idle, label-side: right),
  transition(<idle>, <charge>, bend: 25deg, label: labels.idle-charge, label-side: left, label-pos: 0.3),
  transition(<charge>, <idle>, bend: 25deg, label: labels.charge-idle, label-side: left),
  transition(<move>, <charge>, bend: 20deg, label: labels.move-charge, label-side: left),
  transition(<charge>, <move>, bend: 20deg, label: labels.charge-move, label-side: left),
  transition(<move>, <depleted>, label: labels.move-depleted, label-side: left),
)

// ---------------------------------------------------------- State machines ----

#section([State machines])

#slide[Some objects react according to their state][
  #set text(size: 19pt)
  #grid(
    columns: (auto, 1fr),
    column-gutter: 28pt,
    row-gutter: 24pt,
    align: horizon,
    sprite(demo + "/level/door.png", scale: 5),
    card[`set_open(true)` starts opening a closed door; on a door that is already open it has no effect.],
    sprite(demo + "/robot/robot.png", scale: 5),
    card[An arrow key moves the robot when it stands still; it does nothing when the battery has run out.],
  )
  #v(0.4em)
  #note[The same event has different effects: the object must remember in which state it is.]
]

#slide[A state machine has states, events and transitions][
  #align(center, door-diagram)
  #v(0.6em)
  #set text(size: 18pt)
  - The machine is always in exactly one state; the black dot marks the initial one.
  - An event can cause a transition to another state. Which transition, if any, depends on the current state.
  #note[Some transitions are caused by calls (`set_open`), others by the passing of time (fully open).]
]

#slide[The door has four states][
  #side-by-side(
    ratios: (1.4fr, 1fr),
    alignment: top,
    code(demo + "/level/door.gd", parts: ("enum Phase", "@export_range", "var _phase"), highlight: ("enum Phase", "var _phase"), size: 14pt),
    [
      #set text(size: 18pt)
      A named `enum` declares a type: `_phase` can only hold one of its values.

      #v(0.4em)
      `_progress` is data, not a state: it says how far the door has moved.

      #v(0.4em)
      #note[The values of an `enum` are integers, as in C++: `Phase.OPEN` is 2.]
    ],
  )
]

#slide[Events change the state][
  #code(demo + "/level/door.gd", parts: ("func set_open",), highlight: ("_phase = ",), size: 15pt)
  #v(0.5em)
  #set text(size: 18pt)
  - The new state depends on the event and on the current one: opening a door that is already open changes nothing.
  - A transition can perform an action: when the door starts closing, its collision shape is enabled again.
]

#slide[The behaviour depends on the current state][
  #side-by-side(
    ratios: (1.5fr, 1fr),
    alignment: top,
    code(demo + "/level/door.gd", parts: ("func _physics_process",), highlight: ("match _phase", "Phase."), size: 12pt),
    [
      #set text(size: 18pt)
      At every physics step the door moves according to its phase.

      #v(0.4em)
      Reaching the end of the movement is an event too: the door switches to `OPEN` or `CLOSED` by itself.

      #v(0.4em)
      #note[`CLOSED` and `OPEN` share one branch: nothing moves.]
    ],
  )
]

#slide[`match` runs the first branch whose pattern fits][
  #set text(size: 17pt)
  #rule-table(
    (auto, 1fr, 1fr),
    table.header([], [*C++ `switch`*], [*GDScript `match`*]),
    [*Branches*], [fall through to the next one without `break`], [only the first matching branch runs; there is no `break`],
    [*Several values*], [consecutive `case` labels], [patterns separated by commas: `Phase.CLOSED, Phase.OPEN:`],
    [*Default*], [`default:`], [the pattern `_`, which fits any value],
    [*Values*], [integers and enumerations], [any type, strings included],
  )
  #v(0.4em)
  #note[If no pattern fits, no branch runs and execution continues after the `match`.]
]

#slide[An `enum` and a `match` are enough for the door][
  #set text(size: 18pt)
  #grid(
    columns: (1fr,),
    row-gutter: 14pt,
    card[*Few states, and they are not going to grow*: a door opens and closes.],
    card[*One method depends on the state*: `_physics_process`, together with the transitions in `set_open`.],
    card[*The states have no data and no parameters of their own*: the duration is the same for opening and closing.],
  )
  #v(0.4em)
  #note[The whole machine fits in one screen of code, and reading it means reading one `match`.]
]

// --------------------------------------------------------- The State pattern ----

#section([The State pattern])

#slide[The robot has four states][
  #align(center, robot-diagram((
    idle-move: event[direction],
    move-idle: event[no direction],
    idle-charge: event[docked],
    charge-idle: event[battery full],
    move-charge: event[docked],
    charge-move: event[direction],
    move-depleted: event[battery empty],
  )))
  #v(0.2em)
  #note[The robot docks by interacting with a charger, and leaves it as soon as the player moves it. `Depleted` has no outgoing transitions: the game is lost.]
]

#slide[Each state of the robot does something different][
  #set text(size: 16pt)
  #rule-table(
    (auto, 1fr, 1.4fr, auto, auto),
    inset: (x: 10pt, y: 10pt),
    table.header([*State*], [*On entry*], [*At every physics step*], [*Interaction key*], [*On exit*]),
    [`Idle`], [stops], [waits for a direction or a charger], [interacts], [],
    [`Move`], [], [moves and drains the battery], [interacts], [],
    [`Charge`], [stops], [recharges, until full or a direction], [ignored], [undocks],
    [`Depleted`], [switches off], [nothing], [ignored], [],
  )
  #v(0.4em)
  #note[Four methods depend on the state, and some states have parameters of their own, such as the speed of `Move`.]
]

#slide[The State pattern turns each state into an object][
  #side-by-side(
    ratios: (1.7fr, 1fr),
    align(center, graph(
      spacing: (1em, 2.4em),
      uml-class((1, 0), "StateMachine", members: ("_current_state: State",), name: <machine>),
      uml-class((1, 1), "State", abstract: true, members: ("enter()", "exit()", "handle_input(event)", "*physics_update(delta)"), name: <state>),
      uml-class((0, 2), "RobotIdleState", name: <idle>),
      uml-class((1, 2), "RobotMoveState", name: <move>),
      uml-class((2, 2), "RobotChargeState", name: <charge>),
      associates(<machine>, <state>, label: event[current], label-side: left),
      inherits(<idle>, <state>),
      inherits(<move>, <state>),
      inherits(<charge>, <state>),
    )),
    [
      #set text(size: 18pt)
      Each state is a class with its own version of the methods that depend on the state.

      #v(0.4em)
      The machine calls them on the current state; changing state means replacing that object.

      #v(0.4em)
      #note[_"Allow an object to alter its behavior when its internal state changes."_ (Gamma, Helm, Johnson, Vlissides, _Design Patterns_)]
    ],
  )
]

#slide[The participants of the pattern][
  #set text(size: 18pt)
  #rule-table(
    (auto, 1fr, 1fr),
    table.header([*Participant*], [*Role*], [*In the game*]),
    [Context], [delegates to the current state and changes it], [#cls("StateMachine"), inside #cls("Robot")],
    [State], [declares the methods common to every state], [#cls("State"), #cls("RobotState")],
    [Concrete state], [implements the behaviour of one state], [#cls("RobotIdleState"), #cls("RobotMoveState"), #cls("RobotChargeState"), #cls("RobotDepletedState")],
  )
  #v(0.4em)
  #note[The robot provides the operations (`move`, `stop`, `dock`); the states decide when to use them.]
]

#slide[The base class declares what every state can do][
  #side-by-side(
    ratios: (1.3fr, 1fr),
    alignment: top,
    code(demo + "/common/state_machine/state.gd", parts: ("@abstract", "signal transition_requested", "func enter", "func exit", "func handle_input", "@abstract func physics_update", "func _transition_to"), highlight: ("@abstract func", "signal"), size: 11.5pt),
    [
      #set text(size: 18pt)
      Every method has an empty default, except `physics_update`, which each concrete state must implement.

      #v(0.4em)
      A state asks for a transition by emitting a signal: it does not call the machine, its parent.

      #v(0.4em)
      #note[`update` (every frame) is also available and left empty here.]
    ],
  )
]

#slide[The machine delegates to the current state][
  #code(demo + "/common/state_machine/state_machine.gd", parts: ("func _process", "func _physics_process", "func _unhandled_input"), highlight: ("_current_state.",), size: 15pt)
  #v(0.4em)
  #set text(size: 18pt)
  - The engine calls the virtual methods of the machine; the machine passes the call to the current state.
  - `_current_state` has type `State`: the version that runs is the one of the concrete state, by dynamic binding.
]

#slide[Changing state means leaving one state and entering another][
  #side-by-side(
    ratios: (1.6fr, 1fr),
    alignment: top,
    code(demo + "/common/state_machine/state_machine.gd", parts: ("func _change_state",), highlight: (".exit()", ".enter()", "_current_state = next_state"), size: 11.5pt),
    [
      #set text(size: 18pt)
      The old state is left with `exit`, the new one is entered with `enter`.

      #v(0.4em)
      The machine listens only to the current state, so only that state can request a transition.

      #v(0.4em)
      #note[The assertions stop the game if a transition was not set, or points outside the machine.]
    ],
  )
]

#slide[A concrete state implements its behaviour and its transitions][
  #side-by-side(
    ratios: (1.5fr, 1fr),
    alignment: top,
    code(demo + "/robot/states/robot_move_state.gd", parts: ("class_name", "@export_range", "func handle_input", "func physics_update"), highlight: ("_transition_to(",), size: 11.5pt),
    [
      #set text(size: 18pt)
      `physics_update` checks the events in order of priority, then moves the robot.

      #v(0.4em)
      After a transition the method returns: the rest belongs to the state that is being left.

      #v(0.4em)
      #note[The speed is a parameter of the state, set in the Inspector.]
    ],
  )
]

#slide[The robot states share a base class][
  #code(demo + "/robot/states/robot_state.gd", parts: ("@abstract", "@onready", "func _interact_on"), highlight: ("owner as Robot",), size: 15pt)
  #v(0.4em)
  #set text(size: 18pt)
  - `owner` is the root of the scene the node belongs to: for the states of the robot, the robot itself.
  - `_interact_on` is used by `Idle` and `Move`; `Charge` and `Depleted` ignore the interaction key.
  #note[#cls("State") does not know the robot: the same machine drives any kind of object.]
]

#slide[The machine starts when the robot is ready][
  #code(demo + "/common/state_machine/state_machine.gd", parts: ("func _ready",), highlight: ("await owner.ready",), size: 16pt)
  #v(0.4em)
  #set text(size: 18pt)
  - Children are ready before their parent: when the machine is ready, the `@onready` variables of the robot are not set yet.
  - `await owner.ready` suspends `_ready` until the robot emits `ready`; only then is the initial state entered.
]

#slide[States are child nodes of the machine][
  #side-by-side(
    ratios: (1fr, 1.1fr),
    scene-tree(
      (level: 0, icon: "CharacterBody2D", name: "Robot", role: "actor"),
      (level: 1, icon: "Sprite2D", name: "Sprite2D"),
      (level: 1, icon: "Sprite2D", name: "ParcelSprite"),
      (level: 1, icon: "CollisionShape2D", name: "CollisionShape2D"),
      (level: 1, icon: "Area2D", name: "Interactor"),
      (level: 1, icon: "Node", name: "StateMachine", role: "machine"),
      (level: 2, icon: "Node", name: "Idle", role: "state"),
      (level: 2, icon: "Node", name: "Move", role: "state", selected: true),
      (level: 2, icon: "Node", name: "Charge", role: "state"),
      (level: 2, icon: "Node", name: "Depleted", role: "state"),
      (level: 1, icon: "AnimationPlayer", name: "AnimationPlayer"),
      (level: 1, icon: "Node", name: "StateAnimator"),
    ),
    align(center, crop("editor-robot-move-large", (1437, 170, 402, 355), width: 11cm)),
  )
  #v(0.3em)
  #note[Each state is a plain `Node` with a state script; its parameters and transitions appear in the Inspector.]
]

#slide[Transitions are references set in the Inspector][
  #align(center, robot-diagram((
    idle-move: reference[on_move],
    move-idle: reference[on_stop],
    idle-charge: reference[on_dock],
    charge-idle: reference[on_full],
    move-charge: reference[on_dock],
    charge-move: reference[on_move],
    move-depleted: reference[on_depleted],
  )))
  #v(0.2em)
  #note[Each arrow is an exported variable of the state it leaves. The state diagram is stored in the scene, and a state script does not name the other states.]
]

#slide[Following one transition][
  #set text(size: 16pt)
  #rule-table(
    (auto, auto, 1fr),
    inset: (x: 10pt, y: 9pt),
    table.header([], [*Who*], [*What*]),
    [1], [`Move`], [`physics_update` finds the robot docked and calls `_transition_to(on_dock)`],
    [2], [`Move`], [emits `transition_requested(Charge)`],
    [3], [`StateMachine`], [`_change_state(Charge)`: calls `Move.exit()` and disconnects from `Move`],
    [4], [`StateMachine`], [connects to `Charge` and calls `Charge.enter()`, which stops the robot],
    [5], [`StateMachine`], [emits `state_changed(Charge)`],
    [6], [`Move`], [returns from `physics_update`],
  )
  #v(0.3em)
  #note[`emit` is synchronous: steps 2 to 5 happen inside the call of step 1. From the next physics step the machine calls `Charge`.]
]

#slide[`exit` runs whatever the next state is][
  #side-by-side(
    ratios: (1.4fr, 1fr),
    alignment: top,
    code(demo + "/robot/states/robot_charge_state.gd", parts: ("func enter", "func exit", "func physics_update"), highlight: ("func exit", "_robot.undock()"), size: 12.5pt),
    [
      #set text(size: 18pt)
      The charge ends in two ways: the player moves the robot, or the battery is full.

      #v(0.4em)
      In both cases the robot must leave the charger: the action belongs to `exit`, written once.

      #v(0.4em)
      #note[`enter` and `exit` keep the setup and the cleanup of a state next to each other.]
    ],
  )
]

#slide[Adding a state does not change the machine][
  #set text(size: 18pt)
  + Write a script that extends `RobotState` and implements `physics_update`, exporting its transitions as `State` variables.
  + Add a node with that script under `StateMachine` and set its transitions in the Inspector.
  + Set a transition to the new state in the states that lead to it.
  #v(0.4em)
  #card[`State` and `StateMachine` do not change, and neither do the states that do not lead to the new one. Classes open to extension and closed to modification follow the _open/closed principle_.]
]

#slide[Choosing between an `enum` and the State pattern][
  #set text(size: 17pt)
  #rule-table(
    (1.2fr, 1fr, 1fr),
    table.header([], [*Door*: `enum` and `match`], [*Robot*: State pattern]),
    [Methods that depend on the state], [one], [four],
    [Actions when the state changes], [spread over `set_open` and `_physics_process`], [in `enter` and `exit` of the state],
    [Parameters of a state], [none], [speed of `Move`],
    [Where a state is described], [in one branch of each `match`], [in one class],
    [Adding a state], [changes the `enum` and every `match`], [adds a class and a node],
  )
  #v(0.4em)
  #note[Both are state machines. The State pattern pays off as the number of states and of state-dependent methods grows.]
]

#slide[Next lesson: scene inheritance and data][
  #set text(size: 20pt)
  #grid(
    columns: (1fr,),
    row-gutter: 14pt,
    [Shelves, bays, chargers and switches: one base scene, inherited and specialised.],
    [Parcel types as data: resources instead of subclasses.],
  )
]
