extends SceneTree
## Plays the main mechanics of a match: picking up and delivering a parcel,
## moving, charging, opening the door and running out of battery. The same
## checks run on the game and on the alternative designs.
## Usage: godot --headless --path . -s tests/match.gd

const SCENES: Array[String] = [
	"res://level/warehouse.tscn",
	"res://alternatives/enum_robot/enum_robot_demo.tscn",
	"res://alternatives/direct_switch/direct_switch_demo.tscn",
]

var _failures: int = 0
var _scene: String = ""


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for scene: String in SCENES:
		_scene = scene.get_file()
		await _play(scene)
	print("match: %s" % ("OK" if _failures == 0 else "%d FAILED" % _failures))
	quit(0 if _failures == 0 else 1)


func _play(path: String) -> void:
	var scene: Node = (load(path) as PackedScene).instantiate()
	root.add_child(scene)
	await _frames(2)
	var warehouse: Warehouse = scene as Warehouse if scene is Warehouse else scene.get_child(0) as Warehouse
	var robot: Robot = warehouse.get_node(^"%Robot")
	var shelf: Shelf = warehouse.get_node(^"%Shelves/Shelf1")
	var bay: Bay = warehouse.get_node(^"%Bays/BayA")
	var hud: Hud = warehouse.get_node(^"%Hud")

	# To the left of the shelf: below it, Shelf4 would be just as close.
	robot.global_position = shelf.global_position + Vector2(-16, 0)
	await _frames(2)
	_press(&"interact")
	await _frames(2)
	_check(robot.is_carrying() and robot.get_parcel().get_destination() == &"A", "the robot picks up the parcel")
	_check(not shelf.can_interact(robot), "the shelf is empty")

	robot.global_position = bay.global_position
	await _frames(2)
	_press(&"interact")
	await _frames(2)
	_check(not robot.is_carrying(), "the robot delivers the parcel")
	var progress: Label = hud.get_node(^"%ProgressLabel")
	_check(progress.text == "Parcels left: 7   Score: 10", "the HUD shows the delivery (%s)" % progress.text)

	var start: Vector2 = robot.global_position
	var charge: float = robot.battery.get_charge()
	Input.action_press(&"move_up")
	await _frames(30)
	Input.action_release(&"move_up")
	await _frames(2)
	_check(robot.global_position.y < start.y - 10.0, "the robot moves")
	_check(robot.battery.get_charge() < charge, "moving consumes the battery")
	_check(robot.velocity.is_zero_approx(), "the robot stops")

	var charger: Charger = warehouse.get_node(^"World/Markings/Chargers/Charger1")
	robot.global_position = charger.global_position
	await _frames(2)
	_press(&"interact")
	await _frames(2)
	_check(robot.is_docked() and not robot.battery.is_full(), "the robot docks to the charger")
	await _frames(60)
	_check(robot.battery.is_full() and not robot.is_docked(), "the robot charges and leaves the charger")

	var switch: Interactable = warehouse.get_node(^"World/Markings/Switch")
	var door: Door = warehouse.get_node(^"World/Entities/Door")
	var door_shape: CollisionShape2D = door.get_node(^"%CollisionShape2D")
	robot.global_position = switch.global_position
	await _frames(2)
	_press(&"interact")
	await _frames(45)
	_check(door_shape.disabled, "the switch opens the door")

	robot.battery.drain(robot.battery.get_charge() - 0.01)
	Input.action_press(&"move_down")
	await _frames(5)
	Input.action_release(&"move_down")
	await _frames(2)
	_check(robot.battery.is_empty(), "the battery runs out")
	var message: Control = hud.get_node(^"%Message")
	_check(message.visible, "the HUD shows the end of the match")
	var stopped: Vector2 = robot.global_position
	Input.action_press(&"move_down")
	await _frames(10)
	Input.action_release(&"move_down")
	_check(robot.global_position == stopped, "a robot with an empty battery does not move")

	scene.queue_free()
	await _frames(2)


func _frames(count: int) -> void:
	for i: int in count:
		await physics_frame


func _press(action: StringName) -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	var release: InputEventAction = InputEventAction.new()
	release.action = action
	Input.parse_input_event(release)
	# The events are queued until the next process frame, but the test waits
	# for physics frames: dispatching them now makes the timing deterministic.
	Input.flush_buffered_events()


func _check(condition: bool, description: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAILED (%s): %s" % [_scene, description])
