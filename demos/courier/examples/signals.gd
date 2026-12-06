extends SceneTree
## Usage: godot --headless --path . -s examples/signals.gd


func _initialize() -> void:
	var battery: Battery = Battery.new(10.0)
	battery.charge_changed.connect(_on_battery_charge_changed)
	battery.depleted.connect(_on_battery_depleted)
	print("drain 4")
	battery.drain(4.0)
	print("drain 8")
	battery.drain(8.0)
	print("done")
	quit()


func _on_battery_charge_changed(charge: float, capacity: float) -> void:
	print("  charge changed: %.0f of %.0f" % [charge, capacity])


func _on_battery_depleted() -> void:
	print("  depleted")
