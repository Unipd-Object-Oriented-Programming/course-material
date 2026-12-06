class_name Charger
extends Interactable
## Charging pad: a robot docked to it recharges its battery.

## Charge supplied, in units per second.
@export_range(1.0, 100.0, 1.0, "suffix:/s") var charge_rate: float = 25.0


func can_interact(robot: Robot) -> bool:
	return not robot.is_docked() and not robot.battery.is_full()


func _on_interact(robot: Robot) -> void:
	robot.dock(self)


## Recharges [param battery] for [param delta] seconds.
func charge(battery: Battery, delta: float) -> void:
	battery.recharge(charge_rate * delta)
