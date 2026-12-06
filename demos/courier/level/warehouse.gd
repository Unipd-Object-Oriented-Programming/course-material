class_name Warehouse
extends Node2D
## Game level: counts the deliveries and ends the match.

var _remaining: int = 0
var _score: int = 0

@onready var _robot: Robot = %Robot
@onready var _hud: Hud = %Hud
@onready var _shelves: Node = %Shelves
@onready var _bays: Node = %Bays


func _ready() -> void:
	_remaining = _shelves.get_child_count()
	for bay: Bay in _bays.get_children():
		bay.delivered.connect(_on_bay_delivered)
	_robot.battery.depleted.connect(_on_battery_depleted)
	_hud.show_progress(_remaining, _score)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"restart"):
		get_tree().reload_current_scene()


func _on_bay_delivered(_parcel: Parcel, reward: int) -> void:
	_remaining -= 1
	_score += reward
	_hud.show_progress(_remaining, _score)
	if _remaining == 0:
		_robot.process_mode = Node.PROCESS_MODE_DISABLED
		_hud.show_message("All parcels delivered\nPress R to play again")


func _on_battery_depleted() -> void:
	_hud.show_message("The battery is empty\nPress R to try again")
