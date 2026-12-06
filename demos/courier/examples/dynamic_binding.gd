extends SceneTree
## Usage: godot --headless --path . -s examples/dynamic_binding.gd

const STANDARD: ParcelType = preload("res://parcels/types/standard.tres")


func _initialize() -> void:
	var battery: Battery = Battery.new(100.0)
	battery.drain(30.0)
	print("charge: %.0f of %.0f" % [battery.get_charge(), battery.get_capacity()])

	var parcels: Array[Parcel] = [
		Parcel.new(STANDARD, &"A"),
		ExpressParcel.new(STANDARD, &"B", 20.0, 15),
	]
	for parcel: Parcel in parcels:
		print("%s: %d points" % [parcel.describe(), parcel.get_reward(12.0)])
	quit()
