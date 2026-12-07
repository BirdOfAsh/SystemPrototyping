@tool
class_name ComponentManager extends Node

## The node having components applied to it
@export var node_reference : Node

## Dictionary where all components are stored, accessable by thier global class
var component_dict : Dictionary[Script, BaseComponent]


func _ready() -> void:
	# Autofill node_reference when initally making the node in editor
	if Engine.is_editor_hint():
		editor_autofill()
		return
	
	add_components_to_dict()
	call_component_setup()


## Gives the [member node_reference] to all components so they have a reference to
## the object.
func call_component_setup() -> void:
	for comp : BaseComponent in component_dict.values() as Array[BaseComponent]:
		comp.component_setup(node_reference)


## Add all of the children under this node who are [BaseComponent] into the
## [member component_dict].
func add_components_to_dict() -> void:
	for child in get_children():
		if child is not BaseComponent: continue
		
		child = child as BaseComponent
		component_dict.set(child.get_script(), child)


## Returns if this object has a certain component on it by passing in the 
## global class [param script] as a parameter.
func has_component(script : Script) -> bool:
	return component_dict.has(script)


## Returns the [BaseComponent] object given a global class [param script]. [br]
## Returns null if there is no [BaseComponent] for the [param script].
func get_component(script : Script) -> BaseComponent:
	return component_dict[script]


## Returns all components in the [member component_dict] of a certain type as an
## [Array] of [BaseComponent]s.
func get_components_of_type(script : Script) -> Array[BaseComponent]:
	var array_of_comps : Array[BaseComponent]
	for comp in component_dict.values():
		if !is_instance_of(comp, script) : continue
		
		array_of_comps.append(comp)
	
	return array_of_comps


## Automatically fill [member reference_node] when creating this node in the editor.
func editor_autofill() -> void:
	# Return if no autofill is needed
	if node_reference != null: return
	
	# Get the parent node and assign it as the default node reference
	var parent_node : Node = get_parent()
	if parent_node != null:
		node_reference = parent_node
