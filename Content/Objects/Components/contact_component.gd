## Component for [PhysicsObject3D] that checks velocity when contacting another object or terrain.
class_name ContactComponent extends PhysObj3DComponent

## Minimum speed required to trigger when first contacting another object or terrain.
@export var velocity_threshold : float = 5.0

var _was_in_contact : bool = false


func integrate_forces(state : PhysicsDirectBodyState3D) -> void:
	var is_in_contact : bool = state.get_contact_count() > 0
	if is_in_contact and not _was_in_contact:
		_check_contact_velocity(state)
	_was_in_contact = is_in_contact


## Evaluates the current linear velocity magnitude on initial contact.
func _check_contact_velocity(state : PhysicsDirectBodyState3D) -> void:
	var speed : float = state.linear_velocity.length()
	print("%s contacted at velocity %.2f (threshold: %.2f)" % [phys_obj.name, speed, velocity_threshold])
	if speed > velocity_threshold:
		_on_threshold_exceeded(speed)
	else:
		print("%s contact velocity did not exceed threshold." % phys_obj.name)


## Placeholder hook for subclasses once this component is made abstract.
func _on_threshold_exceeded(speed : float) -> void:
	print("%s exceeded contact velocity threshold (%.2f > %.2f)!" % [phys_obj.name, speed, velocity_threshold])
