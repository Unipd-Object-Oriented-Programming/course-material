class_name Sweeper
extends AnimatableBody2D
## Cleaning machine that patrols an aisle back and forth.

## Movement speed, in pixels per second.
@export_range(0.0, 200.0, 1.0, "suffix:px/s") var speed: float = 30.0
## Direction of the aisle.
@export var direction: Vector2 = Vector2.RIGHT
## Length of the aisle, in pixels.
@export_range(0.0, 400.0, 1.0, "suffix:px") var distance: float = 128.0

var _start: Vector2
var _end: Vector2
var _target: Vector2


func _ready() -> void:
	_start = position
	_end = position + direction.normalized() * distance
	_target = _end


func _physics_process(delta: float) -> void:
	position = position.move_toward(_target, speed * delta)
	if position == _target:
		_target = _start if _target == _end else _end
