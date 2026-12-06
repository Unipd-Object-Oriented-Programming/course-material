class_name FlaggedParcel
extends RefCounted
## Alternative design: a single parcel class whose deadline is zero for
## ordinary parcels, instead of the [ExpressParcel] subclass.

var _type: ParcelType
var _destination: StringName
var _deadline: float
var _bonus: int


func _init(type: ParcelType, destination: StringName, deadline: float = 0.0, bonus: int = 0) -> void:
	_type = type
	_destination = destination
	_deadline = deadline
	_bonus = bonus


## Returns the points earned by delivering the parcel [param seconds] seconds
## after it was picked up.
func get_reward(seconds: float) -> int:
	if _deadline > 0.0 and seconds <= _deadline:
		return _type.reward + _bonus
	return _type.reward


## Returns a description of the parcel.
func describe() -> String:
	var text: String = "%s parcel for bay %s" % [_type.display_name, _destination]
	if _deadline > 0.0:
		text += ", express within %d seconds" % roundi(_deadline)
	return text
