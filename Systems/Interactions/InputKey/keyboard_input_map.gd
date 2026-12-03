class_name KeyboardInputMap extends CustomInputMap

@warning_ignore("enum_variable_without_default")
@export var key_button : Key

func create_input_event() -> void:
	var input : InputEventKey = InputEventKey.new()
	input.keycode = key_button
	add_concurrent_key_press_data(input)
