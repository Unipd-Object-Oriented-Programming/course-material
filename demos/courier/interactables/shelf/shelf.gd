@tool
class_name Shelf
extends Interactable
## Shelf holding a parcel waiting to be picked up.
##
## The script runs in the editor too ([code]@tool[/code]), so that the kind of
## parcel set in the Inspector is visible while editing the level.

## Kind of the parcel.
@export var parcel_type: ParcelType:
	set(value):
		parcel_type = value
		_update_appearance()
## Name of the bay the parcel must be delivered to.
@export var destination: StringName = &"A"
## Deadline of an express parcel, in seconds; zero for a parcel without one.
@export_range(0.0, 120.0, 1.0, "suffix:s") var express_deadline: float = 0.0:
	set(value):
		express_deadline = value
		_update_appearance()
## Bonus points of an express parcel delivered in time.
@export_range(0, 100, 1) var express_bonus: int = 15

var _parcel: Parcel = null

@onready var _parcel_sprite: Sprite2D = %ParcelSprite
@onready var _express_mark: CanvasItem = %ExpressMark


func _ready() -> void:
	_update_appearance()
	if Engine.is_editor_hint():
		return
	if express_deadline > 0.0:
		_parcel = ExpressParcel.new(parcel_type, destination, express_deadline, express_bonus)
	else:
		_parcel = Parcel.new(parcel_type, destination)


func can_interact(robot: Robot) -> bool:
	return _parcel != null and not robot.is_carrying()


func _on_interact(robot: Robot) -> void:
	robot.pick_up(_parcel)
	_parcel = null
	_parcel_sprite.hide()
	_express_mark.hide()


func _update_appearance() -> void:
	# The setters also run before the node is ready, when the children are not
	# available yet: _ready updates the appearance in that case.
	if not is_node_ready():
		return
	_parcel_sprite.modulate = parcel_type.color if parcel_type != null else Color.WHITE
	_express_mark.visible = express_deadline > 0.0
