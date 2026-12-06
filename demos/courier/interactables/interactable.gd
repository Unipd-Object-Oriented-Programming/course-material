@abstract
class_name Interactable
extends Area2D
## Object the robot can interact with.
##
## [method interact] is the same for every object: subclasses define when the
## interaction is possible by overriding [method can_interact], and what it
## does by overriding [method _on_interact].

@onready var _prompt: CanvasItem = %Prompt


## Interacts with [param robot], if possible.
func interact(robot: Robot) -> void:
	if can_interact(robot):
		_on_interact(robot)


## Whether [param robot] can interact with the object now. By default it can.
func can_interact(_robot: Robot) -> bool:
	return true


## Shows or hides the interaction prompt.
func set_highlighted(highlighted: bool) -> void:
	_prompt.visible = highlighted


## Effect of the interaction on [param robot].
@abstract func _on_interact(robot: Robot) -> void
