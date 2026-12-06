// Lesson 6: designing state machines from requirements, states and data,
// guards and actions.
#import "theme.typ": *

#let demo = "/demos/courier"

#show: presentation.with(number: 6, title: "Designing with states")

#cover(
  number: 6,
  title: [Designing with states],
  subtitle: [From requirements to state diagrams, states and data, guards and actions],
)

#let card(body) = block(inset: 16pt, radius: 6pt, fill: colors.panel, width: 100%, body)
#let rule-table(columns, inset: (x: 12pt, y: 11pt), ..cells) = table(
  columns: columns,
  stroke: (x, y) => if y == 0 { (bottom: 1.5pt + colors.ink) } else { (bottom: 0.75pt + colors.rule) },
  inset: inset,
  ..cells,
)
#let requirement(id, body) = grid(
  columns: (auto, 1fr),
  column-gutter: 12pt,
  text(weight: "bold", fill: colors.muted, id), body,
)
#let impossible = text(fill: colors.faint)[cannot occur]
#let none-cell = text(fill: colors.faint)[–]

// State diagram of the robot, with the same layout as in the previous
// lessons. Only the states in `shown` are drawn, with the transitions between
// them; `labels` overrides the default text of the transitions.
#let robot-diagram(shown: ("idle", "move", "charge", "depleted"), labels: (:), body: (:), spacing: (13em, 7.5em), charge-move-pos: 0.6) = {
  let label(key, default) = labels.at(key, default: event(default))
  let name(key, default) = body.at(key, default: default)
  let has(..keys) = keys.pos().all(k => k in shown)
  let parts = (
    initial((-0.4, 0), name: <start>),
    state((0, 0), name("idle", [Idle]), name: <idle>),
    transition(<start>, <idle>),
  )
  if has("move") {
    parts.push(state((1, 0), name("move", [Move]), name: <move>))
    parts.push(transition(<idle>, <move>, bend: 15deg, label: label("idle-move", [direction]), label-side: left))
    parts.push(transition(<move>, <idle>, bend: 15deg, label: label("move-idle", [no direction]), label-side: right))
  }
  if has("charge") {
    parts.push(state((0, 1), name("charge", [Charge]), name: <charge>))
    parts.push(transition(<idle>, <charge>, bend: 25deg, label: label("idle-charge", [docked]), label-side: left, label-pos: 0.3))
    parts.push(transition(<charge>, <idle>, bend: 25deg, label: label("charge-idle", [battery full]), label-side: left))
    parts.push(transition(<move>, <charge>, bend: 20deg, label: label("move-charge", [docked]), label-side: left))
    parts.push(transition(<charge>, <move>, bend: 20deg, label: label("charge-move", [direction]), label-side: right, label-pos: charge-move-pos))
  }
  if has("depleted") {
    parts.push(state((1, 1), name("depleted", [Depleted]), name: <depleted>))
    parts.push(transition(<move>, <depleted>, label: label("move-depleted", [battery empty]), label-side: left))
  }
  graph(spacing: spacing, ..parts)
}

// State with entry and exit actions, in UML notation.
#let with-actions(name, ..actions) = {
  set align(left)
  align(center, text(weight: "semibold", name))
  line(length: 100%, stroke: 0.75pt + colors.state)
  text(font: mono, size: 12pt, weight: "regular", actions.pos().join(linebreak()))
}

// --------------------------------------------------- From requirements to states ----

#section([From requirements to states])

#slide[The requirements of the robot][
  #set text(size: 18pt)
  #grid(
    columns: (1fr,),
    row-gutter: 12pt,
    card(requirement[R1][The arrow keys move the robot; when they are released, the robot stops.]),
    card(requirement[R2][The interaction key acts on the nearest object, whether the robot stands still or moves.]),
    card(requirement[R3][Moving consumes the battery; a parcel slows the robot down and increases the consumption.]),
    card(requirement[R4][A robot docked to a charger recharges until the battery is full or the robot is moved. While charging it does not interact.]),
    card(requirement[R5][When the battery runs out, the robot stops for good.]),
  )
]

#slide[A state is a period in which the reactions do not change][
  #set text(size: 19pt)
  - In a state the object reacts to every event in a fixed way; a transition changes those reactions.
  - Candidate states come from the requirements: what the object does when nothing happens, and which events change the way it reacts.
  - A state is named after what the object is doing or how it is: `Idle`, `Move`, `Charge`, `Depleted`.
  #v(0.4em)
  #note[The requirements describe the robot standing still, moving, charging and with an empty battery. These are the four candidate states.]
]

#slide[Events come from the player, from other objects and from data][
  #set text(size: 18pt)
  #rule-table(
    (auto, auto, 1fr),
    table.header([*Event*], [*Source*], [*How the robot notices it*]),
    [direction, no direction], [player], [`get_input_direction()` at every physics step],
    [interaction key], [player], [`handle_input` receives the input event],
    [docked], [another object], [the charger calls `dock`; the state checks `is_docked()`],
    [battery full, battery empty], [data], [the state checks the battery after changing it],
  )
  #v(0.4em)
  #note[Some events are conditions that become true. Each one is checked by the state in which it can occur.]
]

#slide[Moving and standing still: R1 and R2][
  #align(center, robot-diagram(shown: ("idle", "move")))
  #v(0.4em)
  #set text(size: 18pt)
  - Both states react to the interaction key in the same way, so R2 adds no state.
  - `Idle` is the initial state, since the robot is still when the match starts.
]

#slide[Charging adds a state: R4][
  #align(center, robot-diagram(shown: ("idle", "move", "charge")))
  #v(0.2em)
  #note[The robot can dock while standing or moving. In `Charge` the interaction key is ignored, as R4 requires.]
]

#slide[Running out adds a final state: R5][
  #align(center, robot-diagram())
  #v(0.2em)
  #note[Only `Move` consumes the battery (R3), so `battery empty` leaves only from `Move`. `Depleted` has no outgoing transitions.]
]

#slide[The state transition table][
  #set text(size: 15pt)
  #rule-table(
    (auto, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
    inset: (x: 8pt, y: 10pt),
    table.header([], [*direction*], [*no direction*], [*interaction key*], [*docked*], [*battery full*], [*battery empty*]),
    [`Idle`], [→ `Move`], none-cell, [interacts], [→ `Charge`], none-cell, impossible,
    [`Move`], none-cell, [→ `Idle`], [interacts], [→ `Charge`], none-cell, [→ `Depleted`],
    [`Charge`], [→ `Move`], none-cell, [ignored], none-cell, [→ `Idle`], impossible,
    [`Depleted`], [ignored], none-cell, [ignored], impossible, impossible, impossible,
  )
  #v(0.4em)
  #note[The table has a cell for each pair of state and event. A dash means that the event leaves the state unchanged. "Cannot occur" must follow from the design, for example from the battery draining only in `Move`.]
]

#slide[Simultaneous events need a priority][
  #side-by-side(
    ratios: (1.5fr, 1fr),
    alignment: top,
    code(demo + "/robot/states/robot_move_state.gd", parts: ("func physics_update",), highlight: ("if _robot.is_docked()", "if direction.is_zero_approx()", "if _robot.battery.is_empty()"), size: 13pt),
    [
      #set text(size: 18pt)
      The order of the checks is the priority: docking first, then stopping, then the battery.

      #v(0.4em)
      A robot that docks while a direction is held enters `Charge`, which stops it and leaves at its first step.

      #v(0.4em)
      #note[As a consequence the robot charges only while it stands still, as stated in R4.]
    ],
  )
]

// ------------------------------------------------------------ State or data ----

#section([State or data])

#slide[Carrying a parcel changes speed and consumption][
  #code(demo + "/robot/robot.gd", parts: ("func move",), highlight: ("speed_factor", "drain_factor"), size: 14pt)
  #v(0.4em)
  #set text(size: 18pt)
  - With or without a parcel, the robot reacts to the same events in the same way (R3).
  - The parcel changes only two factors used by `move`, so carrying is modelled as data of the robot.
]

#slide[The parcel modelled as a state][
  #set text(size: 18pt)
  #rule-table(
    (1fr, auto, auto),
    table.header([], [*States*], [*Transitions*]),
    [Parcel as data], [4], [7],
    [Parcel as a state], [7], [18],
  )
  #v(0.4em)
  - Every state that can carry a parcel would have a copy: `Idle` and `IdleCarrying`, `Move` and `MoveCarrying`, `Charge` and `ChargeCarrying`.
  - Every transition would be repeated in both copies, plus picking up and handing over.
  #note[Modelling an independent aspect with states multiplies the number of states. The effect is known as _state explosion_.]
]

#slide[Deciding between a state and data][
  #set text(size: 17pt)
  #rule-table(
    (auto, 1fr, auto),
    inset: (x: 10pt, y: 10pt),
    table.header([*Candidate*], [*Do the reactions to events change?*], [*Modelled as*]),
    [carrying a parcel], [no: only speed and consumption], [data of the robot],
    [low battery], [no: only the colour of the bar in the HUD], [data of the battery],
    [docked to a charger], [yes: the robot recharges and ignores the interaction key], [state `Charge`],
    [door half open], [no: the same movement, at a different point], [data of the door],
    [express parcel], [no: only the reward], [data of the parcel],
  )
]

#slide[Independent aspects belong to separate machines][
  #set text(size: 18pt)
  #grid(
    columns: (1fr,),
    row-gutter: 14pt,
    card[*Each object has its own machine*: the door and the robot change state independently, and neither knows the state of the other.],
    card[*An aspect with reactions of its own*, independent of the others, gets a second machine instead of being multiplied with the existing states.],
    card[*UML statecharts* model this with _orthogonal regions_: parts of the same object that are each in their own state.],
  )
]

// ------------------------------------------------------ Guards and actions ----

#section([Guards and actions])

#slide[A transition has an event, a guard and an action][
  #set text(size: 18pt)
  #align(center, text(font: mono, size: 24pt)[event \[guard\] / action])
  #v(0.6em)
  #rule-table(
    (auto, 1fr),
    table.header([*Part*], [*Example*]),
    [event], [`set_open(false)` on the door],
    [guard], [`[battery empty]`: a condition that must hold for the transition to happen],
    [action], [`/ enable collision`: done while changing state],
  )
  #v(0.4em)
  #note[Each part is optional. The robot's transitions depend on conditions checked at every physics step and are drawn with their guards only; strict UML writes such a condition as a _change event_, `when(battery empty)`.]
]

#slide[A state can have entry and exit actions][
  #align(center, robot-diagram(
    spacing: (13em, 3.6em),
    charge-move-pos: 0.3,
    labels: (
      idle-move: event[\[direction\]],
      move-idle: event[\[no direction\]],
      idle-charge: event[\[docked\]],
      charge-idle: event[\[battery full\]],
      move-charge: event[\[docked\]],
      charge-move: event[\[direction\]],
      move-depleted: event[\[battery empty\]],
    ),
    body: (
      idle: with-actions[Idle][entry / stop()],
      move: with-actions[Move][do / move()],
      charge: with-actions[Charge][entry / stop()][do / charge()][exit / undock()],
      depleted: with-actions[Depleted][entry / power_off()],
    ),
  ))
  #v(0.2em)
  #note[`entry` and `exit` run on every transition into or out of the state; `do` runs as long as the state is active.]
]

#slide[From the notation to the code][
  #side-by-side(
    ratios: (1.3fr, 1fr),
    alignment: top,
    code(demo + "/robot/states/robot_charge_state.gd", parts: ("func enter", "func exit", "func physics_update"), size: 13pt),
    [
      #set text(size: 17pt)
      #rule-table(
        (auto, 1fr),
        inset: (x: 8pt, y: 9pt),
        table.header([*Notation*], [*Code*]),
        [`entry /`], [`enter`],
        [`exit /`], [`exit`],
        [`do /`], [`physics_update`],
        [`[guard]`], [`if` in `physics_update`],
        [target], [`_transition_to(on_…)`],
      )
    ],
  )
]

#slide[Transitions are decided by the current state][
  #side-by-side(
    ratios: (1fr, 1fr),
    alignment: top,
    code(demo + "/robot/states/robot_move_state.gd", parts: ("func physics_update",), highlight: ("battery.is_empty()", "on_depleted"), dim: true, size: 11.5pt),
    code(demo + "/level/warehouse.gd", parts: ("func _ready", "func _on_battery_depleted"), highlight: ("depleted.connect", "func _on_battery_depleted"), dim: true, size: 11.5pt),
  )
  #v(0.3em)
  #note[`Move` checks the battery after using it; the level observes `depleted` to show the message. The machine changes state only on request of the current state, so no other object can move the robot to a state that the diagram does not allow.]
]

#slide[Parameters of the states and data of the robot][
  #set text(size: 18pt)
  #rule-table(
    (auto, 1fr, 1fr),
    table.header([], [*In the state*], [*In the robot*]),
    [*Examples*], [`speed` of `Move`], [battery, parcel, charger],
    [*Used by*], [that state only], [several states, the HUD, the level],
    [*Lifetime*], [the state node exists for the whole match], [the robot's lifetime],
  )
  #v(0.4em)
  #note[A state node is not recreated when it is entered again. A value that must start afresh on each entry, such as a timer, is reset in `enter`.]
]

// ------------------------------------------------------- Checking the design ----

#section([Checking the design])

#slide[A test of the charging transitions][
  #code(demo + "/tests/match.gd", parts: ("var charger: Charger",), highlight: ("_check(",), size: 13pt)
  #v(0.3em)
  #note[The test moves the robot as the player would and checks its observable behaviour: docking, charging and leaving the charger. It does not depend on the active state, so it is valid for any implementation of the same diagram.]
]

#slide[A checklist for a state diagram][
  #set text(size: 17pt)
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 14pt,
    row-gutter: 12pt,
    card[Every state can be reached from the initial state.],
    card[Every state, except the final ones, has a way out.],
    card[Every event has a decided reaction in every state.],
    card[Events that can happen together have a priority.],
    card[Aspects that change only values are modelled as data.],
    card[Only the current state requests a transition.],
  )
]

#slide[Next lesson: alternative designs][
  #set text(size: 20pt)
  #grid(
    columns: (1fr,),
    row-gutter: 14pt,
    [The same game designed in different ways, all of them working.],
    [Trade-offs between the designs, and type checks for validation, not dispatch.],
  )
]
