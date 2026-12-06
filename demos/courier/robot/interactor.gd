class_name Interactor
extends Area2D
## Component that lets a [Robot] interact with the nearest [Interactable] in
## range, and highlights it.
##
## The objects in range are selected through the collision mask, which detects
## only the [code]interactables[/code] layer.

## Robot that performs the interactions.
@export var robot: Robot

var _target: Interactable = null


func _physics_process(_delta: float) -> void:
	_set_target(_find_nearest())


## Interacts with the highlighted object, if any.
func interact() -> void:
	if _target != null:
		_target.interact(robot)


## Enables or disables the component.
func set_enabled(enabled: bool) -> void:
	set_physics_process(enabled)
	if not enabled:
		_set_target(null)


func _find_nearest() -> Interactable:
	var nearest: Interactable = null
	var nearest_distance: float = INF
	for area: Area2D in get_overlapping_areas():
		# The collision mask guarantees that the area is an Interactable.
		var interactable: Interactable = area as Interactable
		if not interactable.can_interact(robot):
			continue
		var distance: float = global_position.distance_squared_to(interactable.global_position)
		if distance < nearest_distance:
			nearest = interactable
			nearest_distance = distance
	return nearest


func _set_target(target: Interactable) -> void:
	if target == _target:
		return
	if _target != null:
		_target.set_highlighted(false)
	_target = target
	if _target != null:
		_target.set_highlighted(true)
