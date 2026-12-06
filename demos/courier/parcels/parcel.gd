class_name Parcel
extends RefCounted
## Parcel to deliver to a bay.

var _type: ParcelType
var _destination: StringName


func _init(type: ParcelType, destination: StringName) -> void:
	_type = type
	_destination = destination


## Returns the kind of the parcel.
func get_type() -> ParcelType:
	return _type


## Returns the name of the bay the parcel must be delivered to.
func get_destination() -> StringName:
	return _destination


## Returns the points earned by delivering the parcel [param seconds] seconds
## after it was picked up.
func get_reward(_seconds: float) -> int:
	return _type.reward


## Returns a description of the parcel.
func describe() -> String:
	return "%s parcel for bay %s" % [_type.display_name, _destination]
