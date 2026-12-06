class_name RobotDepletedState
extends RobotState
## The battery has run out: the robot is switched off for good.


func enter() -> void:
	_robot.power_off()


func physics_update(_delta: float) -> void:
	pass
