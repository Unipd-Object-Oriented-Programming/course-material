class_name EnumRobot
extends Robot
## Alternative design: the behaviour of the robot is a [code]match[/code] on an
## enumeration, instead of a hierarchy of states.

## The four modes of the robot.
enum Mode { IDLE, MOVE, CHARGE, DEPLETED }

## Movement speed without parcels, in pixels per second.
@export_range(0.0, 300.0, 1.0, "suffix:px/s") var speed: float = 60.0

var _mode: Mode = Mode.IDLE


func _unhandled_input(event: InputEvent) -> void:
	match _mode:
		Mode.IDLE, Mode.MOVE:
			if event.is_action_pressed(&"interact"):
				interact()


func _physics_process(delta: float) -> void:
	var direction: Vector2 = get_input_direction()
	match _mode:
		Mode.IDLE:
			if is_docked():
				_change_mode(Mode.CHARGE)
			elif not direction.is_zero_approx():
				_change_mode(Mode.MOVE)
		Mode.MOVE:
			if is_docked():
				_change_mode(Mode.CHARGE)
			elif direction.is_zero_approx():
				_change_mode(Mode.IDLE)
			else:
				move(direction, speed, delta)
				if battery.is_empty():
					_change_mode(Mode.DEPLETED)
		Mode.CHARGE:
			if not direction.is_zero_approx():
				_change_mode(Mode.MOVE)
			else:
				get_charger().charge(battery, delta)
				if battery.is_full():
					_change_mode(Mode.IDLE)
		Mode.DEPLETED:
			pass


func _change_mode(next_mode: Mode) -> void:
	if _mode == Mode.CHARGE:
		undock()
	_mode = next_mode
	match _mode:
		Mode.IDLE, Mode.CHARGE:
			stop()
		Mode.DEPLETED:
			power_off()
