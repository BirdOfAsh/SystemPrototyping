## This is a PhysObj3DComponent class for handling picking up PhysicalObject3D
class_name PickablePhysObj3DComponent extends PhysObj3DComponent

## The pickable layer for all [PhysicsObject3D]
const PHYS_PICKABLE_LAYER : int = 5

## Critical damping amount
const DAMPING : float = 1.0
## Share of the force cap reserved for braking
const BRAKE_FRACTION : float = 0.7

const TARGET_VELOCITY_FILTER_TIME : float = 0.05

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


func set_target_marker(new_target_marker : Marker3D) -> void:
	target_point = new_target_marker


func apply_force_towards_point(state : PhysicsDirectBodyState3D) -> void:
	# Same PD behavior, expressed as a speed limit plus a velocity-matching term
	var tau : float = maxf(1.0 / (2.0 * DAMPING * stiffness), state.step)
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

	var force : Vector3 = (acceleration * phys_obj.mass).limit_length(max_force)
	state.apply_central_force(force)
	#_debug_report(state, distance, force)


func _max_object_speed() -> float:
	return sqrt(2.0 * BRAKE_FRACTION * (max_force / phys_obj.mass) * overshoot_budget)


var reference_frame : Node3D:
	set(new_frame):
		reference_frame = new_frame
		_reset_frame_tracking()

var _last_frame_transform : Transform3D = Transform3D.IDENTITY


func _reset_frame_tracking() -> void:
	if reference_frame != null:
		_last_frame_transform = reference_frame.global_transform


func integrate_forces(state : PhysicsDirectBodyState3D) -> void:
	if not picked or target_point == null:
		return
	var frame_delta : Transform3D = _consume_frame_delta()
	_carry_with_frame(state, frame_delta)
	_update_target_velocity(state.step, frame_delta)
	apply_force_towards_point(state)


## Share of the body's turn that carries the held object directly.
## 1.0 = rigid (exact), 0.0 = fully followed like pitch.
const TURN_CARRY : float = 0.5


func _consume_frame_delta() -> Transform3D:
	if reference_frame == null:
		return Transform3D.IDENTITY
	var now : Transform3D = reference_frame.global_transform
	var last : Transform3D = _last_frame_transform
	_last_frame_transform = now
	var full_turn : Quaternion = (now.basis * last.basis.inverse()).get_rotation_quaternion()
	var carried_turn : Quaternion = Quaternion.IDENTITY.slerp(full_turn, TURN_CARRY)
	# Rotate by the carried share about the old origin, then move to the new origin
	return Transform3D(Basis(carried_turn), now.origin) * Transform3D(Basis.IDENTITY, -last.origin)


func _carry_with_frame(state : PhysicsDirectBodyState3D, frame_delta : Transform3D) -> void:
	if frame_delta.is_equal_approx(Transform3D.IDENTITY):
		return
	state.transform = frame_delta * state.transform
	state.linear_velocity = frame_delta.basis * state.linear_velocity
	state.angular_velocity = frame_delta.basis * state.angular_velocity


func _update_target_velocity(delta : float, frame_delta : Transform3D) -> void:
	var new_position : Vector3 = target_point.global_position
	var carried_last : Vector3 = frame_delta * last_target_position
	var raw : Vector3 = (new_position - carried_last) / delta
	var alpha : float = 1.0 - exp(-delta / TARGET_VELOCITY_FILTER_TIME)
	target_velocity = target_velocity.lerp(raw, alpha).limit_length(_max_object_speed())
	# target_velocity = Vector3.ZERO   # uncomment to test without the velocity matching
	last_target_position = new_position


var _saved_gravity_scale : float = 1.0
var _saved_linear_damp : float = 0.0
var _saved_linear_damp_mode : RigidBody3D.DampMode = RigidBody3D.DAMP_MODE_COMBINE
var _ignored_bodies : Array[PhysicsBody3D] = []


func pick_up(new_target : Marker3D, new_frame : Node3D, ignored_bodies : Array[PhysicsBody3D] = []) -> void:
	if picked:
		return
	reference_frame = new_frame
	target_point = new_target
	_hold_physics_on(ignored_bodies)
	picked = true


func put_down() -> void:
	
	if not picked:
		return
	picked = false
	_hold_physics_off()
	target_point = null
	reference_frame = null


func _hold_physics_on(ignored_bodies : Array[PhysicsBody3D]) -> void:
	_saved_gravity_scale = phys_obj.gravity_scale
	_saved_linear_damp = phys_obj.linear_damp
	_saved_linear_damp_mode = phys_obj.linear_damp_mode
	phys_obj.gravity_scale = 0.0
	phys_obj.linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	phys_obj.linear_damp = 0.0
	_ignored_bodies = ignored_bodies
	for body in _ignored_bodies:
		phys_obj.add_collision_exception_with(body)
		body.add_collision_exception_with(phys_obj)


func _hold_physics_off() -> void:
	phys_obj.gravity_scale = _saved_gravity_scale
	phys_obj.linear_damp_mode = _saved_linear_damp_mode
	phys_obj.linear_damp = _saved_linear_damp
	for body in _ignored_bodies:
		phys_obj.remove_collision_exception_with(body)
		body.remove_collision_exception_with(phys_obj)
	_ignored_bodies = []


const DEBUG_PRINT : bool = true
var _debug_tick : int = 0


func _debug_report(state : PhysicsDirectBodyState3D, distance : float, force : Vector3) -> void:
	if not DEBUG_PRINT:
		return
	_debug_tick += 1
	if _debug_tick % 6 != 0:   # every 6th tick, about 20 lines per second at 120 Hz
		return
	print("dist %.3f  obj %.2f / cap %.2f  hand %.2f  force %3.0f%%" % [
		distance,
		state.linear_velocity.length(),
		_max_object_speed(),
		target_velocity.length(),
		100.0 * force.length() / max_force])
