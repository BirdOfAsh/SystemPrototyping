class_name ExampleBlankComponent extends BaseComponent

var object_reference: Node3D


func _assign_owner(owner_node: Node) -> void:
	object_reference = owner_node as Node3D


func _setup() -> void:
	pass # Any further initialization can be put here
