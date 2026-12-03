class_name MouseButtonInputMap extends CustomInputMap

@export var mouse_button : MouseButtonMask = MouseButtonMask.MOUSE_BUTTON_MASK_LEFT

func create_input_event() -> void:
	var input : InputEventMouseButton = InputEventMouseButton.new()
	input.button_mask = mouse_button
	add_concurrent_key_press_data(input)
