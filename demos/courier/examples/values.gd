extends SceneTree
## Usage: godot --headless --path . -s examples/values.gd


func _initialize() -> void:
	var start: Vector2 = Vector2(16, 32)
	var target: Vector2 = start
	target.x = 64
	print("start %s, target %s" % [start, target])

	var battery: Battery = Battery.new(100.0)
	var same: Battery = battery
	same.drain(30.0)
	print("battery %.0f, same %.0f" % [battery.get_charge(), same.get_charge()])
	quit()
