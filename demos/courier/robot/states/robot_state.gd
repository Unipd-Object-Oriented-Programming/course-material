@abstract
class_name RobotState
extends State
## Robot state: gives subclasses access to the [Robot].

@onready var _robot: Robot = owner as Robot


## Makes the robot interact if [param event] is the interaction command.
func _interact_on(event: InputEvent) -> void:
	if event.is_action_pressed(&"interact"):
		_robot.interact()
