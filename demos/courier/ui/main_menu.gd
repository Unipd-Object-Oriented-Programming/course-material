class_name MainMenu
extends Control
## Title screen: starts the match or quits the game.

## Scene of the match.
@export_file("*.tscn") var match_scene: String = "res://level/warehouse.tscn"

@onready var _play_button: Button = %PlayButton
@onready var _quit_button: Button = %QuitButton


func _ready() -> void:
	_play_button.pressed.connect(_on_play_button_pressed)
	_quit_button.pressed.connect(_on_quit_button_pressed)
	# In a web page the game cannot close its window.
	_quit_button.visible = not OS.has_feature("web")
	_play_button.grab_focus()


func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file(match_scene)


func _on_quit_button_pressed() -> void:
	get_tree().quit()
