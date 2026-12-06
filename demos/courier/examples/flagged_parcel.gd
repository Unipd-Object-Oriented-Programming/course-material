extends SceneTree
## Usage: godot --headless --path . -s examples/flagged_parcel.gd

const STANDARD: ParcelType = preload("res://parcels/types/standard.tres")


func _initialize() -> void:
	var parcels: Array[FlaggedParcel] = [
		FlaggedParcel.new(STANDARD, &"A"),
		FlaggedParcel.new(STANDARD, &"B", 20.0, 15),
	]
	for parcel: FlaggedParcel in parcels:
		print("%s: %d points" % [parcel.describe(), parcel.get_reward(12.0)])
	quit()
