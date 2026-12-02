@abstract class_name BaseComponent extends Node
## The [BaseComponent] class is the base class for all composition components. [br]
##
## It allows for polymorphic calling of setup functions with static typing done in it's
## sub-classes. The referenced object and [method component_setup] definition needs to
## be defined in the sub-class. [br]
## See code example below for reference: [br]
##
##[codeblock]
## class_name SecondaryComponent extends BaseComponent
##
##var object_reference : Node3D
##
##
##func component_setup(obj_ref : Node3D) -> void:
##    object_reference = obj_ref
##[/codeblock]

## The component_setup function sets the reference object that that component is a part of. [br]
## Sub-classes of the [BaseComponent] should assign [param obj_ref] a type and assign
## [member object_reference] to it. This allows [member object_reference] to be treated
## as [param obj_ref]'s class. [br]
## See code example below for reference: [br]
##[codeblock]
##func component_setup(obj_ref : Node3D) -> void:
##    object_reference = obj_ref
##[/codeblock]
@warning_ignore("unused_parameter")
func component_setup(obj_ref) -> void: pass
