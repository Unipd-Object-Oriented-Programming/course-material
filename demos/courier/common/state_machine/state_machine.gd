@tool
class_name StateMachine
extends Node
## Finite-state machine that delegates its behaviour to the current state.
##
## The states are child nodes deriving from [State]. The machine does not know
## the concrete types of the states: it starts from [member initial_state] and
## follows the transitions requested by the current state.
##
## The script also runs in the editor ([code]@tool[/code]) to report a wrong
## configuration in the Scene dock.

## Emitted after every change of state.
signal state_changed(new_state: State)

## State active at startup.
@export var initial_state: State:
	set(value):
		initial_state = value
		update_configuration_warnings()

var _current_state: State


func _ready() -> void:
	if Engine.is_editor_hint():
		child_order_changed.connect(update_configuration_warnings)
		return
	assert(initial_state != null, "%s: initial_state not set" % owner.name)
	# The states can use the owner only once it is ready.
	await owner.ready
	_change_state(initial_state)


func _process(delta: float) -> void:
	if _current_state != null:
		_current_state.update(delta)


func _physics_process(delta: float) -> void:
	if _current_state != null:
		_current_state.physics_update(delta)


func _unhandled_input(event: InputEvent) -> void:
	if _current_state != null:
		_current_state.handle_input(event)


func _get_configuration_warnings() -> PackedStringArray:
	var warnings: PackedStringArray = []
	if initial_state == null:
		warnings.append("Set initial_state to one of the states.")
	for child: Node in get_children():
		if not child is State:
			warnings.append("%s is not a State: give it a state script." % child.name)
	return warnings


## Returns the active state.
func get_current_state() -> State:
	return _current_state


func _change_state(next_state: State) -> void:
	assert(next_state != null, "%s: transition to a null state" % owner.name)
	assert(next_state.get_parent() == self, "%s: %s does not belong to this machine" % [owner.name, next_state.name])
	if _current_state != null:
		_current_state.exit()
		_current_state.transition_requested.disconnect(_change_state)
	_current_state = next_state
	_current_state.transition_requested.connect(_change_state)
	_current_state.enter()
	state_changed.emit(_current_state)
