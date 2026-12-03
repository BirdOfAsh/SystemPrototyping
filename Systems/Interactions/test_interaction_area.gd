class_name TestInteractionArea extends AbstractInteractionArea


func is_correct_input_given() -> bool:
	if Input.is_action_just_pressed(input.action_name):
		return true
	return false


func fade_in_hover_effect() -> void:
	pass


func fade_out_hover_effect() -> void:
	pass


func do_interaction(raycast : InteractionRaycast) -> void:
	print("interacted!")
