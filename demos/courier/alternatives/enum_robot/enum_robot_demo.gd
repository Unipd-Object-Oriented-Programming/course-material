extends VariantDemo
## Plays the warehouse with an [EnumRobot] in place of the [Robot].

const ENUM_ROBOT: PackedScene = preload("res://alternatives/enum_robot/enum_robot.tscn")


func _customize(warehouse: Warehouse) -> void:
	var robot: EnumRobot = ENUM_ROBOT.instantiate() as EnumRobot
	_replace(warehouse, ^"World/Entities/Robot", robot)
	var hud: Hud = warehouse.get_node(^"%Hud")
	hud.robot = robot
