class_name Battery
extends RefCounted
## Rechargeable battery of the robot.

## Emitted when the charge changes.
signal charge_changed(charge: float, capacity: float)
## Emitted when the charge reaches zero.
signal depleted

var _capacity: float
var _charge: float


func _init(capacity: float) -> void:
	_capacity = capacity
	_charge = capacity


## Returns the current charge.
func get_charge() -> float:
	return _charge


## Returns the maximum charge.
func get_capacity() -> float:
	return _capacity


## Whether the battery is empty.
func is_empty() -> bool:
	return _charge <= 0.0


## Whether the battery is fully charged.
func is_full() -> bool:
	return _charge >= _capacity


## Consumes [param amount] units of charge, down to zero.
func drain(amount: float) -> void:
	if is_empty():
		return
	_charge = maxf(_charge - amount, 0.0)
	charge_changed.emit(_charge, _capacity)
	if is_empty():
		depleted.emit()


## Adds [param amount] units of charge, up to the capacity.
func recharge(amount: float) -> void:
	_charge = minf(_charge + amount, _capacity)
	charge_changed.emit(_charge, _capacity)
