@abstract class_name BaseComponent extends Node
## The [BaseComponent] is the base component for all composition components and should
## be extended from to create specialized components. [br]
##
## An example of how to set up a subclass is shown below:
##
## [codeblock]
## class_name ExampleBlankComponent extends BaseComponent
##
## var object_reference: Node3D
##
##
## func _assign_owner(owner_node: Node) -> void:
##     object_reference = owner_node as Node3D
##
## func _setup() -> void:
##    pass # Any further initialization can be put here
## [/codeblock]


## Sets the [param owner_node] as a reference to the component and runs [method _setup]
## for any other initialization.
func component_setup(owner_node: Node) -> void:
	_assign_owner(owner_node)
	_setup()


## An optional overridable function for initialization once [method _assign_owner]
## has been run and it's parameter owner_node has been set.
func _setup() -> void: pass


## This assigns the node that the component composes as a reference so that it
## can manipulate [param owner_node]. [br]
##
## To implement this you need to assign param [owner_node] to a variable of
## type [Node] or a subclass of [Node] and cast it to the variable's type.
## [br]
## An example of how to implement is shown below:
## [br]
## [codeblock]
## func _assign_owner(owner_node: Node) -> void:
##     object_reference = owner_node as Node3D
## [/codeblock]
@abstract func _assign_owner(owner_node: Node) -> void
