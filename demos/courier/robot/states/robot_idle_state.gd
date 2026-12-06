class_name RobotIdleState
extends RobotState
## The robot stands still.

## State entered when the player moves the robot.
@export var on_move: State
## State entered when the robot docks to a charger.
@export var on_dock: State


func enter() -> void:
	_robot.stop()


func handle_input(event: InputEvent) -> void:
	_interact_on(event)


func physics_update(_delta: float) -> void:
	if _robot.is_docked():
		_transition_to(on_dock)
	elif not _robot.get_input_direction().is_zero_approx():
		_transition_to(on_move)
