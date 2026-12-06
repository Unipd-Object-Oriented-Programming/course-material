class_name Robot
extends CharacterBody2D
## Battery-powered robot that carries one parcel at a time.
##
## The robot provides the operations (moving, carrying, docking); its states
## decide when to use them.

## Emitted when the robot picks up or hands over a parcel.
signal parcel_changed(parcel: Parcel)

## Battery consumption while moving, in units of charge per second.
@export_range(0.0, 50.0, 0.5, "suffix:/s") var drain_rate: float = 4.0

## Battery of the robot, created together with it.
var battery: Battery = Battery.new(100.0)

var _parcel: Parcel = null
var _pickup_time: float = 0.0
var _charger: Charger = null

@onready var _sprite: Sprite2D = %Sprite2D
@onready var _parcel_sprite: Sprite2D = %ParcelSprite
@onready var _interactor: Interactor = %Interactor


## Returns the movement direction requested by the player.
func get_input_direction() -> Vector2:
	return Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")


## Moves the robot along [param direction] at [param speed] pixels per second
## for [param delta] seconds, handling collisions and consuming the battery.
## A carried parcel slows the robot down and increases the consumption.
func move(direction: Vector2, speed: float, delta: float) -> void:
	var speed_factor: float = 1.0
	var drain_factor: float = 1.0
	if _parcel != null:
		speed_factor = _parcel.get_type().speed_factor
		drain_factor = _parcel.get_type().drain_factor
	velocity = direction.normalized() * speed * speed_factor
	if not is_zero_approx(direction.x):
		_sprite.flip_h = direction.x < 0.0
	move_and_slide()
	battery.drain(drain_rate * drain_factor * delta)


## Stops the robot.
func stop() -> void:
	velocity = Vector2.ZERO


## Interacts with the nearest interactable object in range, if any.
func interact() -> void:
	_interactor.interact()


## Switches the robot off for good.
func power_off() -> void:
	stop()
	_interactor.set_enabled(false)
	_sprite.modulate = Color(0.5, 0.5, 0.5)


## Whether the robot carries a parcel.
func is_carrying() -> bool:
	return _parcel != null


## Returns the carried parcel, or null.
func get_parcel() -> Parcel:
	return _parcel


## Returns the seconds elapsed since the carried parcel was picked up.
func get_carry_time() -> float:
	return _now() - _pickup_time


## Picks up [param parcel]; the robot must not be carrying another one.
func pick_up(parcel: Parcel) -> void:
	assert(_parcel == null, "the robot already carries a parcel")
	_parcel = parcel
	_pickup_time = _now()
	_parcel_sprite.modulate = parcel.get_type().color
	_parcel_sprite.show()
	parcel_changed.emit(_parcel)


## Hands over the carried parcel and returns it.
func hand_over() -> Parcel:
	var parcel: Parcel = _parcel
	_parcel = null
	_parcel_sprite.hide()
	parcel_changed.emit(null)
	return parcel


## Docks the robot to [param charger].
func dock(charger: Charger) -> void:
	_charger = charger


## Leaves the charger.
func undock() -> void:
	_charger = null


## Whether the robot is docked to a charger.
func is_docked() -> bool:
	return _charger != null


## Returns the charger the robot is docked to, or null.
func get_charger() -> Charger:
	return _charger


func _now() -> float:
	return Time.get_ticks_msec() / 1000.0
