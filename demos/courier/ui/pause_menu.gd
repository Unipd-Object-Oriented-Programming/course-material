class_name PauseMenu
extends CanvasLayer
## Pause menu: stops the match and offers to resume it, restart it or go back
## to the title screen.
##
## The menu keeps working while the scene tree is paused because its
## [member Node.process_mode] is [constant Node.PROCESS_MODE_ALWAYS].

## Scene of the title screen.
@export_file("*.tscn") var menu_scene: String = "res://ui/main_menu.tscn"

@onready var _resume_button: Button = %ResumeButton
@onready var _restart_button: Button = %RestartButton
@onready var _menu_button: Button = %MenuButton


func _ready() -> void:
	_resume_button.pressed.connect(close)
	_restart_button.pressed.connect(_on_restart_button_pressed)
	_menu_button.pressed.connect(_on_menu_button_pressed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		if visible:
			close()
		else:
			open()
		get_viewport().set_input_as_handled()


## Pauses the match and shows the menu.
func open() -> void:
	get_tree().paused = true
	show()
	_resume_button.grab_focus()


## Hides the menu and resumes the match.
func close() -> void:
	hide()
	get_tree().paused = false


func _on_restart_button_pressed() -> void:
	close()
	get_tree().reload_current_scene()


func _on_menu_button_pressed() -> void:
	close()
	get_tree().change_scene_to_file(menu_scene)
