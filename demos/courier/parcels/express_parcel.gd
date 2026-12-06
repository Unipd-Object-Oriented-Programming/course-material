class_name ExpressParcel
extends Parcel
## Parcel with a deadline: delivered in time, it earns a bonus.

var _deadline: float
var _bonus: int


func _init(type: ParcelType, destination: StringName, deadline: float, bonus: int) -> void:
	super(type, destination)
	_deadline = deadline
	_bonus = bonus


## Returns the deadline, in seconds.
func get_deadline() -> float:
	return _deadline


func get_reward(seconds: float) -> int:
	if seconds <= _deadline:
		return super(seconds) + _bonus
	return super(seconds)


func describe() -> String:
	return super() + ", express within %d seconds" % roundi(_deadline)
