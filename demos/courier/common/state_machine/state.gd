@abstract
class_name State
extends Node
## State of a [StateMachine].
##
## Each concrete state derives from this class and overrides the virtual
## methods to implement its behaviour. Transitions happen through
## [method _transition_to], passing a reference to another state of the same
## machine, usually exported and connected from the editor:
## [codeblock]
## @export var on_stop: State
## [/codeblock]

## Emitted when the state asks the machine to switch to [param next_state].
signal transition_requested(next_state: State)


## Called when the machine enters this state.
func enter() -> void:
	pass


## Called when the machine leaves this state.
func exit() -> void:
	pass


## Called for each unhandled input event while the state is active.
func handle_input(_event: InputEvent) -> void:
	pass


## Called on every frame while the state is active.
func update(_delta: float) -> void:
	pass


## Called on every physics frame while the state is active.
@abstract func physics_update(delta: float) -> void


## Asks the machine to switch to [param next_state]. Meant for subclasses.
func _transition_to(next_state: State) -> void:
	transition_requested.emit(next_state)
