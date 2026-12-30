class_name RayPhysObj3D extends RayCast3D

@onready var physics_picking_system: PhysicsPickingSystem = %PhysicsPickingSystem

@export var min_ray_length : int = 2

@export var max_ray_length : int = 3

var cur_min_ray_length : int = 0


func _ready() -> void:
	physics_picking_system.last_collision_changed.connect(set_cur_min_ray_length)


func _physics_process(_delta: float) -> void:
	if is_colliding(): update_ray_endpoint_position(get_collision_point())
	elif !is_colliding() and target_position.z != -cur_min_ray_length: target_position.z = -max_ray_length


func update_ray_endpoint_position(collision_position : Vector3) -> void:
	var new_target_position : Vector3 = Vector3(0, 0, clampf(to_local(collision_position).z, -max_ray_length, -cur_min_ray_length)) 
	target_position = new_target_position

	
	physics_picking_system.global_position = to_global(target_position)


func set_cur_min_ray_length(phys_obj : PhysicsObject3D) -> void:
	if phys_obj == null:
		cur_min_ray_length = 0
	else:
		cur_min_ray_length = min_ray_length
