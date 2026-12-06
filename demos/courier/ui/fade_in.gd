class_name FadeIn
extends CanvasLayer
## Covers the screen when the scene starts, then uncovers it gradually and
## removes itself.

## Duration of the fade, in seconds.
@export_range(0.0, 2.0, 0.05, "suffix:s") var duration: float = 0.4

@onready var _cover: ColorRect = %Cover


func _ready() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(_cover, ^"color:a", 0.0, duration)
	tween.tween_callback(queue_free)
