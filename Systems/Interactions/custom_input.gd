class_name CustomInput extends Resource

@export var action_name : String
@export var valid_key_input : Key
@export var valid_mouse_input : MouseButtonMask
@export_group("Flags")
@export var ctrl_pressed : bool = false
@export var alt_pressed : bool = false
@export var shift_pressed : bool = false


func setup() -> void:
	if InputMap.has_action(action_name):
		push_warning("%s: InputMap already has action: %s" % [self, action_name])
		return
	
	InputMap.add_action(action_name)
	
	if valid_key_input:
		var input : InputEventKey = InputEventKey.new()
		input.keycode = valid_key_input
		InputMap.action_add_event(action_name, input)
	if valid_mouse_input != 0:
		var input : InputEventMouseButton = InputEventMouseButton.new()
		input.button_mask = valid_mouse_input
		


	#for keycode in valid_key_input:
		#input.keycode = keycode
		#InputMap.action_add_event(action_name, input)

#
#func ya() -> void:
	#InputMap.add_action("keyboard_wasd_up")
	#var input_wasd : InputEventKey = InputEventKey.new()
	#input_wasd.keycode = KEY_W
	#InputMap.action_add_event("keyboard_wasd_up", input_wasd)
	#InputMap.action_add_event("keyboard_wasd_join", input_wasd)
