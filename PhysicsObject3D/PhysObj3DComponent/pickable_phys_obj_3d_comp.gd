## This is a PhysObj3DComponent class for handling picking up PhysicalObject3D
class_name PickablePhysObj3DComponent extends PhysObj3DComponent

## The pickable layer for all [PhysicsObject3D]
const PHYS_PICKABLE_LAYER : int = 5

## Overall speed (or stiffness) of the pull
@export var stiffness : float = 30.0
## Bounciness of the force, 1.0 is critically damped
@export var damping : float = 1.0


#region Listenable Properties
signal _on_picked_value_changed(value : bool)

## If the object is being pickup up
var picked : bool = false:
	set(new_picked):
		picked = new_picked
		_on_picked_value_changed.emit(picked)

#endregion


var target_point : Marker3D:
	set(new_target_point):
		target_point = new_target_point
		if target_point == null:
			target_velocity = Vector3.INF
			last_target_position = Vector3.INF
		else:
			last_target_position = target_point.global_position


## The reference to the last stored target position, used to calculate velocity
var last_target_position : Vector3 = Vector3.INF

var target_velocity : Vector3 = Vector3.INF


func component_setup(new_phys_obj : PhysicsObject3D) -> void:
	super(new_phys_obj)


func integrate_forces(_state: PhysicsDirectBodyState3D) -> void:
	if picked and target_point != null and target_velocity != null:
		apply_force_towards_point(_state)


func _physics_process(delta: float) -> void:
	if target_point == null: return
	
	calc_target_velocity(target_point.global_position, last_target_position, delta)


func apply_force_towards_point(state : PhysicsDirectBodyState3D) -> void:
	# Proportional gain is how hard to pull the object per meter of distance
	# Futher away the harder it pulls, and pull is zero at the target
	var proportional_gain : float = stiffness * stiffness
	# Resistance to velocity, acts like a shock absorber
	# The difference between the target's velocity and the body's velocity
	# High amounts brakes slower and smoother, but low amounts will bounce
	var derivative_gain : float = 2.0 * damping * stiffness
	var position_error : Vector3 = target_point.global_position - state.transform.origin
	# Make the acceleration the error minus the friction
	var acceleration : Vector3 = proportional_gain * position_error + derivative_gain * (target_velocity - state.linear_velocity)
	
	state.apply_central_force((acceleration * phys_obj.mass))


func pick_up() -> void:
	if picked == false:
		picked = true


func put_down() -> void:
	if picked == true:
		picked = false


func set_target_marker(new_target_marker : Marker3D) -> void:
	target_point = new_target_marker


func calc_target_velocity(new_target_position : Vector3, old_target_position : Vector3, delta : float) -> void:
	target_velocity = (new_target_position - old_target_position)  / delta
	last_target_position = new_target_position
