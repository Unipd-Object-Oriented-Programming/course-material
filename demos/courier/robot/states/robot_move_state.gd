class_name RobotMoveState
extends RobotState
## The robot moves following the controls, consuming its battery.

## Movement speed without parcels, in pixels per second.
@export_range(0.0, 300.0, 1.0, "suffix:px/s") var speed: float = 60.0
## State entered when the player stops the robot.
@export var on_stop: State
## State entered when the robot docks to a charger.
@export var on_dock: State
## State entered when the battery runs out.
@export var on_depleted: State


func handle_input(event: InputEvent) -> void:
	_interact_on(event)


func physics_update(delta: float) -> void:
	if _robot.is_docked():
		_transition_to(on_dock)
		return
	var direction: Vector2 = _robot.get_input_direction()
	if direction.is_zero_approx():
		_transition_to(on_stop)
		return
	_robot.move(direction, speed, delta)
	if _robot.battery.is_empty():
		_transition_to(on_depleted)
