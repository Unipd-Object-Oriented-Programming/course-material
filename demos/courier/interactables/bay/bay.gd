@tool
class_name Bay
extends Interactable
## Area where the parcels addressed to the bay are delivered.
##
## The script runs in the editor too ([code]@tool[/code]), so that the name
## and the colour set in the Inspector are visible while editing the level.

## Emitted when a parcel is delivered, with the points it earned.
signal delivered(parcel: Parcel, reward: int)

## Name of the bay, written on the parcels addressed to it.
@export var bay_name: StringName = &"A":
	set(value):
		bay_name = value
		_update_appearance()
## Colour of the floor markings.
@export var color: Color = Color.WHITE:
	set(value):
		color = value
		_update_appearance()

@onready var _marking: Sprite2D = %Sprite2D
@onready var _label: Label = %Label


func _ready() -> void:
	_update_appearance()


func can_interact(robot: Robot) -> bool:
	return robot.is_carrying() and robot.get_parcel().get_destination() == bay_name


func _on_interact(robot: Robot) -> void:
	var seconds: float = robot.get_carry_time()
	var parcel: Parcel = robot.hand_over()
	delivered.emit(parcel, parcel.get_reward(seconds))


func _update_appearance() -> void:
	# The setters also run before the node is ready, when the children are not
	# available yet: _ready updates the appearance in that case.
	if not is_node_ready():
		return
	_marking.modulate = color
	_label.modulate = color
	_label.text = bay_name
