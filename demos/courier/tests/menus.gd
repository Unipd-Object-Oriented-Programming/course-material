extends SceneTree
## Checks the main menu, the pause menu and the low-battery warning.
## Usage: godot --headless --path . -s tests/menus.gd

var _failures: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	change_scene_to_file("res://ui/main_menu.tscn")
	await _frames(3)
	_check(current_scene is MainMenu, "the game starts from the main menu")
	_press(&"ui_accept")
	await _frames(3)
	_check(current_scene is Warehouse, "Play starts the match")

	var pause_menu: PauseMenu = current_scene.get_node(^"PauseMenu")
	_press(&"pause")
	await _frames(2)
	_check(paused and pause_menu.visible, "Esc pauses the match")
	_press(&"pause")
	await _frames(2)
	_check(not paused and not pause_menu.visible, "Esc resumes the match")

	var robot: Robot = current_scene.get_node(^"%Robot")
	var hud: Hud = current_scene.get_node(^"%Hud")
	var bar: ProgressBar = hud.get_node(^"%BatteryBar")
	var fill: StyleBoxFlat = bar.get_theme_stylebox(&"fill") as StyleBoxFlat
	_check(fill.bg_color == Hud.CHARGE_COLOR, "a full battery is shown in the normal colour")
	robot.battery.drain(robot.battery.get_capacity() * 0.8)
	_check(fill.bg_color == Hud.LOW_CHARGE_COLOR, "a low battery is shown in red")

	pause_menu.open()
	await _frames(2)
	_press(&"ui_down")
	_press(&"ui_down")
	_press(&"ui_accept")
	await _frames(3)
	_check(current_scene is MainMenu and not paused, "Main menu goes back to the title screen")

	print("menus: %s" % ("OK" if _failures == 0 else "%d FAILED" % _failures))
	quit(0 if _failures == 0 else 1)


func _frames(count: int) -> void:
	for i: int in count:
		await process_frame


func _press(action: StringName) -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	var release: InputEventAction = InputEventAction.new()
	release.action = action
	Input.parse_input_event(release)
	Input.flush_buffered_events()


func _check(condition: bool, description: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAILED: %s" % description)
