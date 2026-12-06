class_name DirectSwitch
extends Interactable
## Alternative design: the lever opens and closes its door by calling it
## directly, instead of emitting a signal.

## Door operated by the lever.
@export var door: Door

var _on: bool = false

@onready var _sprite: Sprite2D = %Sprite2D


func _on_interact(_robot: Robot) -> void:
	_on = not _on
	_sprite.frame = 1 if _on else 0
	door.set_open(_on)
