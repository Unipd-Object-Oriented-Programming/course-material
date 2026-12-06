@abstract
class_name VariantDemo
extends Node
## Plays the warehouse with one of its nodes replaced by an alternative design.

const WAREHOUSE: PackedScene = preload("res://level/warehouse.tscn")


func _ready() -> void:
	var warehouse: Warehouse = WAREHOUSE.instantiate() as Warehouse
	_customize(warehouse)
	add_child(warehouse)


## Replaces nodes of [param warehouse] before it enters the scene tree.
@abstract func _customize(warehouse: Warehouse) -> void


## Puts [param replacement] in place of the node at [param path], with the same
## name, position and owner.
func _replace(warehouse: Warehouse, path: NodePath, replacement: Node2D) -> void:
	var original: Node2D = warehouse.get_node(path)
	var parent: Node = original.get_parent()
	var index: int = original.get_index()
	var unique: bool = original.unique_name_in_owner
	replacement.name = original.name
	replacement.position = original.position
	parent.remove_child(original)
	original.free()
	parent.add_child(replacement)
	parent.move_child(replacement, index)
	replacement.owner = warehouse
	replacement.unique_name_in_owner = unique
