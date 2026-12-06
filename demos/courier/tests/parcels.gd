extends SceneTree
## Checks the rewards of parcels and the data of parcel types.
## Usage: godot --headless --path . -s tests/parcels.gd

const STANDARD: ParcelType = preload("res://parcels/types/standard.tres")
const HEAVY: ParcelType = preload("res://parcels/types/heavy.tres")

var _failures: int = 0


func _initialize() -> void:
	var parcel: Parcel = Parcel.new(HEAVY, &"C")
	_check(parcel.get_reward(0.0) == HEAVY.reward, "a parcel earns the reward of its type")
	_check(parcel.get_reward(1000.0) == HEAVY.reward, "a parcel has no deadline")

	var express: Parcel = ExpressParcel.new(STANDARD, &"A", 20.0, 15)
	_check(express.get_reward(20.0) == STANDARD.reward + 15, "in time, an express parcel earns the bonus")
	_check(express.get_reward(20.5) == STANDARD.reward, "late, an express parcel earns only the reward")
	_check(express.get_destination() == &"A", "the destination is kept")

	for path: String in ["standard", "fragile", "heavy"]:
		var type: ParcelType = load("res://parcels/types/%s.tres" % path) as ParcelType
		_check(type != null and type.display_name == path, "%s.tres is a ParcelType" % path)

	print("parcels: %s" % ("OK" if _failures == 0 else "%d FAILED" % _failures))
	quit(0 if _failures == 0 else 1)


func _check(condition: bool, description: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAILED: %s" % description)
