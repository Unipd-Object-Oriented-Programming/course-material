extends SceneTree
## Usage: godot --headless --path . -s examples/type_checks.gd

const STANDARD: ParcelType = preload("res://parcels/types/standard.tres")


func _initialize() -> void:
	var parcels: Array[Parcel] = [
		Parcel.new(STANDARD, &"A"),
		ExpressParcel.new(STANDARD, &"B", 20.0, 15),
	]
	for parcel: Parcel in parcels:
		print("dynamic binding: %s" % parcel.describe())
		print("type checks:     %s" % ParcelText.describe(parcel))
	quit()
