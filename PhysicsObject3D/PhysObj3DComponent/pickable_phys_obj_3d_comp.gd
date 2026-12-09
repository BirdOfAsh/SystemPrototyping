## This is a PhysObj3DComponent class for handling picking up PhysicalObject3D
class_name PickablePhysObj3DComponent extends PhysObj3DComponent

## The pickable layer for all [PhysicsObject3D]
const PHYS_PICKABLE_LAYER : int = 5

## Critical damping amount
const DAMPING : float = 1.0
## Share of the force cap reserved for braking
const BRAKE_FRACTION : float = 0.7

## Overall speed (or stiffness) of the pull
@export var stiffness : float = 30.0
## Meters the object may overshoot when the hand stops suddenly
@export var overshoot_budget : float = 0.3 
## Hand strength in newtons. Mass relative to this is what makes things feel heavy
@export var max_force : float = 300.0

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
			target_velocity = Vector3.ZERO
			last_target_position = Vector3.INF
		else:
			last_target_position = target_point.global_position


## The reference to the last stored target position, used to calculate velocity
var last_target_position : Vector3 = Vector3.INF

var target_velocity : Vector3 = Vector3.ZERO


#func integrate_forces(_state: PhysicsDirectBodyState3D) -> void:
	#if picked and target_point != null:
		#apply_force_towards_point(_state)
#
#
#func _physics_process(delta: float) -> void:
	#if target_point == null: return
	#
	#calc_target_velocity(target_point.global_position, last_target_position, delta)


#func apply_force_towards_point(state : PhysicsDirectBodyState3D) -> void:
	## Proportional gain is how hard to pull the object per meter of distance
	## Futher away the harder it pulls, and pull is zero at the target
	#var proportional_gain : float = stiffness * stiffness
	## Resistance to velocity, acts like a shock absorber
	## The difference between the target's velocity and the body's velocity
	## High amounts brakes slower and smoother, but low amounts will bounce
	#var derivative_gain : float = 2.0 * damping * stiffness
	#var position_error : Vector3 = target_point.global_position - state.transform.origin
	## Make the acceleration the error minus the friction
	#var acceleration : Vector3 = proportional_gain * position_error + derivative_gain * (target_velocity - state.linear_velocity)
	#
	#state.apply_central_force((acceleration * phys_obj.mass))


#func pick_up() -> void:
	#if picked == false:
		#picked = true
#
#
#func put_down() -> void:
	#if picked == true:
		#picked = false


func set_target_marker(new_target_marker : Marker3D) -> void:
	target_point = new_target_marker


#func calc_target_velocity(new_target_position : Vector3, old_target_position : Vector3, delta : float) -> void:
	#target_velocity = (new_target_position - old_target_position)  / delta
	#last_target_position = new_target_position


func apply_force_towards_point(state : PhysicsDirectBodyState3D) -> void:
	# Same PD behavior, expressed as a speed limit plus a velocity-matching term
	var tau : float = 1.0 / (2.0 * DAMPING * stiffness)
	var speed_gain : float = stiffness / (2.0 * DAMPING)
	var max_accel : float = max_force / phys_obj.mass

	var position_error : Vector3 = target_point.global_position - state.transform.origin
	var distance : float = position_error.length()
	var direction : Vector3 = position_error / distance if distance > 0.0001 else Vector3.ZERO

	# Fastest approach speed that can still be stopped within the force cap
	var approach_speed : float = minf(
		speed_gain * distance,
		sqrt(2.0 * max_accel * BRAKE_FRACTION * distance))

	var desired_velocity : Vector3 = direction * approach_speed + target_velocity
	# in apply_force_towards_point, after computing desired_velocity:
	var max_object_speed : float = sqrt(2.0 * max_accel * BRAKE_FRACTION * overshoot_budget)
	desired_velocity = desired_velocity.limit_length(max_object_speed)
	var acceleration : Vector3 = (desired_velocity - state.linear_velocity) / tau

	state.apply_central_force((acceleration * phys_obj.mass).limit_length(max_force))


func calc_target_velocity(new_target_position : Vector3, old_target_position : Vector3, delta : float) -> void:
	target_velocity = ((new_target_position - old_target_position) / delta).limit_length(_max_object_speed())
	last_target_position = new_target_position


func _max_object_speed() -> float:
	return sqrt(2.0 * BRAKE_FRACTION * (max_force / phys_obj.mass) * overshoot_budget)


## The body the hand belongs to (player body now, XROrigin3D in VR). Held objects ride along with it.
var reference_frame : Node3D:
	set(new_frame):
		reference_frame = new_frame
		_reset_frame_tracking()

var _last_frame_transform : Transform3D = Transform3D.IDENTITY
var _frame_delta : Transform3D = Transform3D.IDENTITY


func _reset_frame_tracking() -> void:
	_frame_delta = Transform3D.IDENTITY
	if reference_frame != null:
		_last_frame_transform = reference_frame.global_transform


func _physics_process(delta: float) -> void:
	if target_point == null: return
	_update_frame_delta()
	# Carry last tick's target through the body's motion so only hand motion counts as velocity
	last_target_position = _frame_delta * last_target_position
	calc_target_velocity(target_point.global_position, last_target_position, delta)


func _update_frame_delta() -> void:
	if reference_frame == null:
		_frame_delta = Transform3D.IDENTITY
		return
	var now : Transform3D = reference_frame.global_transform
	_frame_delta = now * _last_frame_transform.affine_inverse()
	_last_frame_transform = now


func integrate_forces(_state: PhysicsDirectBodyState3D) -> void:
	if picked and target_point != null:
		_carry_with_frame(_state)
		apply_force_towards_point(_state)


func _carry_with_frame(state : PhysicsDirectBodyState3D) -> void:
	state.transform = _frame_delta * state.transform
	state.linear_velocity = _frame_delta.basis * state.linear_velocity
	state.angular_velocity = _frame_delta.basis * state.angular_velocity
	_frame_delta = Transform3D.IDENTITY


func pick_up(new_target : Marker3D, new_frame : Node3D) -> void:
	if picked:
		return
	reference_frame = new_frame   # the setter resets frame tracking to the frame's current transform
	target_point = new_target     # the setter records the starting target position
	picked = true


func put_down() -> void:
	if not picked:
		return
	picked = false
	target_point = null
	reference_frame = null
