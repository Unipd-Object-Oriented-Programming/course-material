extends VariantDemo
## Plays the warehouse with a [DirectSwitch] in place of the [Switch].

const DIRECT_SWITCH: PackedScene = preload("res://alternatives/direct_switch/direct_switch.tscn")


func _customize(warehouse: Warehouse) -> void:
	var switch: DirectSwitch = DIRECT_SWITCH.instantiate() as DirectSwitch
	switch.door = warehouse.get_node(^"World/Entities/Door")
	_replace(warehouse, ^"World/Markings/Switch", switch)
