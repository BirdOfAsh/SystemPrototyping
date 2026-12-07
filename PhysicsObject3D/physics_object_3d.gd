## A 3D physcial object class which extends off of [RigidBody3D]. [br]
## This class stores a dictionary of all parameters and delegates the
## physics state to them.
class_name PhysicsObject3D extends RigidBody3D

@export var component_manager: ComponentManager

var phys_comp_array : Array[PhysObj3DComponent]

func _ready() -> void:
	set_collision_info()
	
	var new_phys_comp_array : Array[BaseComponent] = component_manager.get_components_of_type(PhysObj3DComponent)
	for comp : BaseComponent in new_phys_comp_array:
		phys_comp_array.append(comp as PhysObj3DComponent)
	

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	for comp : PhysObj3DComponent in phys_comp_array:
		comp.integrate_forces(state)


func set_collision_info() -> void:
	self.set_collision_layer_value(PickablePhysObj3DComponent.PHYS_PICKABLE_LAYER, true)
