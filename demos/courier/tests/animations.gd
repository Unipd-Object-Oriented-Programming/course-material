extends SceneTree
## Checks the animations: the robot's animation follows its state, the HUD
## highlights the progress, and the fade at the start removes itself.
## Usage: godot --headless --path . -s tests/animations.gd

var _failures: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var warehouse: Warehouse = (load("res://level/warehouse.tscn") as PackedScene).instantiate()
	root.add_child(warehouse)
	await _frames(2)
	var robot: Robot = warehouse.get_node(^"%Robot")
	var player: AnimationPlayer = robot.get_node(^"AnimationPlayer")
	_check(player.current_animation == &"RESET" or not player.is_playing(), "an idle robot is not animated")
	_check(warehouse.has_node(^"FadeIn"), "the match starts covered")
	var progress: Label = warehouse.get_node(^"%Hud/%ProgressLabel")
	_check(progress.modulate != Color.WHITE, "the progress is highlighted")

	Input.action_press(&"move_up")
	await _frames(5)
	_check(player.current_animation == &"Move", "a moving robot plays Move (%s)" % player.current_animation)
	Input.action_release(&"move_up")
	await _frames(3)
	_check(player.current_animation != &"Move", "a robot that stops no longer plays Move")

	var charger: Charger = warehouse.get_node(^"World/Markings/Chargers/Charger1")
	robot.battery.drain(10.0)
	robot.global_position = charger.global_position
	await _frames(2)
	robot.interact()
	await _frames(2)
	_check(player.current_animation == &"Charge", "a charging robot plays Charge (%s)" % player.current_animation)

	await _frames(60)
	_check(not warehouse.has_node(^"FadeIn"), "the fade removes itself")
	_check(progress.modulate == Color.WHITE, "the highlight of the progress fades out")

	print("animations: %s" % ("OK" if _failures == 0 else "%d FAILED" % _failures))
	quit(0 if _failures == 0 else 1)


func _frames(count: int) -> void:
	for i: int in count:
		await physics_frame


func _check(condition: bool, description: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAILED: " + description)
