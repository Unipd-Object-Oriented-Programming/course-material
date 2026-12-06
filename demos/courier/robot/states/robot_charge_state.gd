class_name RobotChargeState
extends RobotState
## The robot stands on a charger and recharges its battery.

## State entered when the player moves the robot away.
@export var on_move: State
## State entered when the battery is full.
@export var on_full: State


func enter() -> void:
	_robot.stop()


func exit() -> void:
	_robot.undock()


func physics_update(delta: float) -> void:
	if not _robot.get_input_direction().is_zero_approx():
		_transition_to(on_move)
		return
	_robot.get_charger().charge(_robot.battery, delta)
	if _robot.battery.is_full():
		_transition_to(on_full)
