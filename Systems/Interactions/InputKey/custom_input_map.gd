@abstract class_name CustomInputMap extends Resource

@warning_ignore("unused_signal")
signal input_just_pressed
@warning_ignore("unused_signal")
signal input_just_released

@export var action_name : String

@export_group("Flags")
@export var ctrl_pressed : bool = false
@export var alt_pressed : bool = false
@export var shift_pressed : bool = false


@abstract func create_input_event() -> void


func add_concurrent_key_press_data(input : InputEventWithModifiers) -> void:
	if ctrl_pressed: input.ctrl_pressed = true
	if alt_pressed: input.alt_pressed = true
	if shift_pressed: input.shift_pressed = true


func setup_signals(input : InputEventWithModifiers) -> void:
	input
