class_name StateAnimator
extends Node
## Plays the animation named after the current state of a [StateMachine].
##
## When the machine enters a state, [member player] plays the animation with
## the same name as the state node, if there is one, and [code]RESET[/code]
## otherwise. The states do not know that they are animated.

## Machine whose states are followed.
@export var machine: StateMachine
## Player that contains the animations, including [code]RESET[/code].
@export var player: AnimationPlayer


func _ready() -> void:
	machine.state_changed.connect(_on_machine_state_changed)


func _on_machine_state_changed(new_state: State) -> void:
	var animation: StringName = new_state.name
	player.play(animation if player.has_animation(animation) else &"RESET")
