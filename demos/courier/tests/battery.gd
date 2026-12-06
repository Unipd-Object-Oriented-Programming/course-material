extends SceneTree
## Checks the charge of the battery and its signals.
## Usage: godot --headless --path . -s tests/battery.gd

var _failures: int = 0


func _initialize() -> void:
	var battery: Battery = Battery.new(10.0)
	_check(battery.is_full() and not battery.is_empty(), "a new battery is full")

	var changes: Array[float] = []
	var depletions: Array[bool] = []
	battery.charge_changed.connect(func(charge: float, _capacity: float) -> void: changes.append(charge))
	battery.depleted.connect(func() -> void: depletions.append(true))

	battery.drain(4.0)
	_check(is_equal_approx(battery.get_charge(), 6.0), "drain subtracts the amount")
	battery.drain(20.0)
	_check(battery.is_empty() and battery.get_charge() == 0.0, "the charge stops at zero")
	_check(depletions.size() == 1, "depleted is emitted once")
	battery.drain(1.0)
	_check(depletions.size() == 1, "an empty battery is not drained again")
	battery.recharge(25.0)
	_check(battery.is_full() and battery.get_charge() == 10.0, "the charge stops at the capacity")
	_check(changes == [6.0, 0.0, 10.0], "charge_changed reports every change")

	print("battery: %s" % ("OK" if _failures == 0 else "%d FAILED" % _failures))
	quit(0 if _failures == 0 else 1)


func _check(condition: bool, description: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAILED: %s" % description)
