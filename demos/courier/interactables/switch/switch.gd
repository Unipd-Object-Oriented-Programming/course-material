class_name Switch
extends Interactable
## Lever that turns something on and off.

## Emitted when the lever changes position.
signal toggled(on: bool)

var _on: bool = false

@onready var _sprite: Sprite2D = %Sprite2D


func _on_interact(_robot: Robot) -> void:
	_on = not _on
	_sprite.frame = 1 if _on else 0
	toggled.emit(_on)
