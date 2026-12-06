extends SceneTree
## Usage: godot --headless --path . -s examples/memory.gd

const STANDARD: ParcelType = preload("res://parcels/types/standard.tres")


func _initialize() -> void:
	var parcel: Parcel = Parcel.new(STANDARD, &"A")
	var carried: Parcel = parcel
	var watcher: WeakRef = weakref(parcel)
	parcel = null
	print("after parcel = null: %s" % _state(watcher))
	print("carried: %s" % carried.describe())
	carried = null
	print("after carried = null: %s" % _state(watcher))

	if true:
		var battery: Battery = Battery.new(100.0)
		watcher = weakref(battery)
		print("inside the block: %s" % _state(watcher))
	print("after the block: %s" % _state(watcher))
	quit()


func _state(watcher: WeakRef) -> String:
	return "alive" if watcher.get_ref() != null else "destroyed"
