@tool
class_name ComponentManager extends Node
## The [ComponentManager] class holds and delegates all child [BaseComponent]s. [br]
## All [BaseComponent] nodes should be made a child of this in the scene hierarchy. [br]
## If any components cannot be made a child of this scene, enable [member use_additional_references]
##then add thier parent to the [member additional_node_references] export.


## The node having components applied to it
@export var node_reference : Node

## If there are additional components not under the [ComponentManager].
@export var use_additional_references : bool = false:
	set(value):
		use_additional_references = value
		notify_property_list_changed()

## Optional secondary nodes which have components not under the manager. [br]
## Add any nodes to this list that have components as their children excluding the
## [ComponentManager].
@export var additional_node_references : Array[Node]

## Dictionary where all components are stored, accessable by thier global class.
var component_dict : Dictionary[Script, BaseComponent]


func _ready() -> void:
	# Autofill node_reference when initally making the node in editor
	if Engine.is_editor_hint():
		_editor_autofill()
		update_configuration_warnings()
		self.child_entered_tree.connect(_connect_warning_signals)
		self.child_exiting_tree.connect(_connect_warning_signals)
		return
	
	_add_components_to_dict()
	_call_component_setup()


func _get_configuration_warnings() -> PackedStringArray:
	var warnings : PackedStringArray = []
	
	if !_has_component_is_scene_tree():
		warnings.append("Configuration Warning: Add a component as a child")

	return warnings


func _validate_property(property: Dictionary) -> void:
	if not use_additional_references:
		match property.name:
			"additional_node_references":
				property.usage &= ~PROPERTY_USAGE_EDITOR


## Gives the [member node_reference] to all components so they have a reference to
## the object.
func _call_component_setup() -> void:
	for comp : BaseComponent in component_dict.values() as Array[BaseComponent]:
		comp.component_setup(node_reference)


## Add all of the children under this node who are [BaseComponent] into the
## [member component_dict], and check [member additional_node_referencess] as well.
func _add_components_to_dict() -> void:
	for child in get_children():
		if child is not BaseComponent: continue
		
		child = child as BaseComponent
		component_dict.set(child.get_script(), child)
	
	# Check for additional refs
	if !use_additional_references: return
	for ref in additional_node_references:
		for ref_child in ref.get_children():
			if ref_child is not BaseComponent: continue
		
			ref_child = ref_child as BaseComponent
			component_dict.set(ref_child.get_script(), ref_child)


## Returns if this object has a certain component on it by passing in the 
## global class [param script] as a parameter.
func has_component(script : Script) -> bool:
	return component_dict.has(script)


## Returns the [BaseComponent] object given a global class [param script]. [br]
## Returns null if there is no [BaseComponent] for the [param script].
func get_component(script : Script) -> BaseComponent:
	return component_dict.get(script)


## Returns all components in the [member component_dict] of a certain type as an
## [Array] of [BaseComponent]s.
func get_components_of_type(script : Script) -> Array[BaseComponent]:
	var array_of_comps : Array[BaseComponent]
	for comp in component_dict.values():
		if !is_instance_of(comp, script) : continue
		
		array_of_comps.append(comp)
	
	return array_of_comps


## Automatically fill [member reference_node] when creating this node in the editor.
func _editor_autofill() -> void:
	# Return if no autofill is needed
	if node_reference != null: return
	
	# Get the parent node and assign it as the default node reference
	var parent_node : Node = get_parent()
	if parent_node != null:
		node_reference = parent_node


## Helps connect the warnings in the editor
func _connect_warning_signals(_node : Node) -> void:
	update_configuration_warnings()


## Editor helper to see if there are [BaseComponent] in the children
func _has_component_is_scene_tree() -> bool:
	for child in get_children():
		if child is BaseComponent: return true
	
	return false
