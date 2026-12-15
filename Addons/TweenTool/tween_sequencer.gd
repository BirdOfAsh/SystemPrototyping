@tool
class_name TweenSequencer extends Node


## Plays the tween in the editor
@export_tool_button("Play Tween", "Play") var play_tween_button : Callable = tween_property_sequence
## Resets the tween immediately
@export_tool_button("Reset Tween", "Stop") var reset_tween_button : Callable = _reset_properties
## Sets the value that the reset button goes to
@export_tool_button("Set Reset Values", "KeyValue") var set_reset_value_button : Callable = _set_reset_properties


## Determines if the array of effects will loop once completed
@export var loop : bool = false

## Starts the array of effects upon all nodes becoming ready
@export var autostart : bool = false

## Array of held [PropertyTween]
@export var tween_array : Array[PropertyTween]


func _ready() -> void:
	if Engine.is_editor_hint(): return
	# Start sequence if autostart is enabled
	if autostart:
		tween_property_sequence()


func tween_property_sequence() -> void:
	
	for tween : PropertyTween in tween_array:
		if tween.autostart == true: tween.autostart = false
		
		tween.tween_property()
		await tween.tween_finished
	
	if loop: tween_property_sequence()


func stop_tween_sequence() -> void:
	for tween : PropertyTween in tween_array:
		tween._stop_tween()


func _reset_properties() -> void:
	if tween_array.is_empty(): return
	
	stop_tween_sequence()
	
	tween_array[0]._reset_properties()


func _set_reset_properties() -> void:
	if tween_array.is_empty(): return
	
	tween_array[0]._set_reset_properties()
