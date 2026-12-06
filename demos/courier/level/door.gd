class_name Door
extends StaticBody2D
## Sliding door, opened and closed through [method set_open].

## The four positions of the door.
enum Phase { CLOSED, OPENING, OPEN, CLOSING }

## Time to open or close the door, in seconds.
@export_range(0.1, 5.0, 0.1, "suffix:s") var duration: float = 0.5

var _phase: Phase = Phase.CLOSED
## Fraction of the door that is open, from 0 to 1.
var _progress: float = 0.0

@onready var _sprite: Sprite2D = %Sprite2D
@onready var _shape: CollisionShape2D = %CollisionShape2D


## Opens the door if [param open] is true, closes it otherwise.
func set_open(open: bool) -> void:
	if open and (_phase == Phase.CLOSED or _phase == Phase.CLOSING):
		_phase = Phase.OPENING
	elif not open and (_phase == Phase.OPEN or _phase == Phase.OPENING):
		_phase = Phase.CLOSING
		_shape.set_deferred(&"disabled", false)


func _physics_process(delta: float) -> void:
	match _phase:
		Phase.OPENING:
			_progress = minf(_progress + delta / duration, 1.0)
			if _progress == 1.0:
				_phase = Phase.OPEN
				_shape.set_deferred(&"disabled", true)
		Phase.CLOSING:
			_progress = maxf(_progress - delta / duration, 0.0)
			if _progress == 0.0:
				_phase = Phase.CLOSED
		Phase.CLOSED, Phase.OPEN:
			return
	var hidden_rows: float = roundf(_progress * 14.0)
	_sprite.region_rect = Rect2(0.0, hidden_rows, 16.0, 16.0 - hidden_rows)
