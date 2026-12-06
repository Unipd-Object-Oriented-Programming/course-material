class_name Hud
extends CanvasLayer
## Game interface: battery, carried parcel, remaining parcels, score and
## end-of-match message.

## Fraction of the capacity below which the battery is shown as low.
const LOW_CHARGE: float = 0.25
## Colour of the battery bar.
const CHARGE_COLOR: Color = Color(0.361, 0.769, 0.431)
## Colour of the battery bar when the battery is low.
const LOW_CHARGE_COLOR: Color = Color(0.878, 0.314, 0.314)

## Duration of the highlight of the progress, in seconds.
const HIGHLIGHT_DURATION: float = 0.6

## Robot whose battery and parcel are shown.
@export var robot: Robot

var _progress_tween: Tween

@onready var _battery_bar: ProgressBar = %BatteryBar
@onready var _battery_fill: StyleBoxFlat = _battery_bar.get_theme_stylebox(&"fill") as StyleBoxFlat
@onready var _parcel_label: Label = %ParcelLabel
@onready var _progress_label: Label = %ProgressLabel
@onready var _message: Control = %Message
@onready var _message_label: Label = %MessageLabel


func _ready() -> void:
	robot.battery.charge_changed.connect(_on_battery_charge_changed)
	robot.parcel_changed.connect(_on_robot_parcel_changed)
	_on_battery_charge_changed(robot.battery.get_charge(), robot.battery.get_capacity())
	_on_robot_parcel_changed(robot.get_parcel())


## Shows the number of parcels still to deliver and the score, highlighting
## them for a moment in the accent colour of the theme.
func show_progress(remaining: int, score: int) -> void:
	_progress_label.text = "Parcels left: %d   Score: %d" % [remaining, score]
	if _progress_tween != null:
		_progress_tween.kill()
	_progress_label.modulate = _progress_label.get_theme_color(&"font_color", &"TitleLabel")
	_progress_tween = create_tween()
	_progress_tween.tween_property(_progress_label, ^"modulate", Color.WHITE, HIGHLIGHT_DURATION)


## Shows [param text] in the middle of the screen.
func show_message(text: String) -> void:
	_message_label.text = text
	_message.show()


func _on_battery_charge_changed(charge: float, capacity: float) -> void:
	_battery_bar.max_value = capacity
	_battery_bar.value = charge
	_battery_fill.bg_color = LOW_CHARGE_COLOR if charge < capacity * LOW_CHARGE else CHARGE_COLOR


func _on_robot_parcel_changed(parcel: Parcel) -> void:
	_parcel_label.text = "Carrying: " + (parcel.describe() if parcel != null else "nothing")
