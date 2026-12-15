@tool
class_name PropertyTween extends PropertyPickerComponent

const PREFIX := "tween_values/"
const FIELDS: Array[String] = ["start", "use_current_as_start", "end", "use_current_as_end", "reset"]

## Plays the tween in the editor
@export_tool_button("Play Tween", "Play") var play_tween_button : Callable = tween_property
## Resets the tween immediately
@export_tool_button("Reset Tween", "Stop") var reset_tween_button : Callable = _reset_properties
## Sets the value that the reset button sets when pressed
@export_tool_button("Set Reset Values", "KeyValue") var set_reset_value_button : Callable = _set_reset_properties

@export_storage var _types: Dictionary = {}   # name -> Variant.Type
@export_storage var _values = {}  # name -> value


@export_category("Universal Parameters")
## Starts the effect upon the node becoming ready
@export var autostart : bool = false

@export_category("Transition Parameters")
## Toggles if the [transition_curve] should be used as the transition type
@export var use_custom_curve : bool = false:
	set(value):
		use_custom_curve = value
		update_configuration_warnings()
		notify_property_list_changed()
## The custom curve transition
@export var transition_curve : Curve:
	set(value):
		transition_curve = value
		update_configuration_warnings()
## Type of [TransitionType] of the tween.
@export var trans_type : Tween.TransitionType
## Type of [EaseType] of the tween.
@export var ease_type : Tween.EaseType
## Duration of the tween as a [float].
@export var tween_duration : float = 1.0


signal tween_finished

## The variable holding the tween.
var tween : Tween


func _assign_owner(_owner_node: Node) -> void: pass


func _ready() -> void:
	selected_properties_changed.connect(property_updated)
	
	super()
	
	# Check if the custom curve is used and if the curve is valid.
	if use_custom_curve and curve_is_valid():
		# Bake the curve once at the beginning so it's more performant when sampling
		transition_curve.bake()
	
	if _has_errors(): return
	
	if Engine.is_editor_hint(): return
	
	if autostart: tween_property()
	


#region EDITOR LOGIC
func property_updated(property_array: Array[Property]) -> void:
	var types := {}
	var values := {}
	for prop in property_array:
		types[prop.name] = prop.type
		for field in FIELDS:
			var key: String = prop.name + "/" + field
			if _values.has(key) and _types.get(prop.name) == prop.type:
				values[key] = _values[key]
			elif field == "reset":
				if target:
					values[key] = target.get_indexed(NodePath(prop.name))
			else:
				values[key] = _default_for(TYPE_BOOL if field.begins_with("use_current_as") else prop.type)
	_types = types
	_values = values
	notify_property_list_changed()


func _get_property_list() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for prop_name in _types:
		for field in FIELDS:
			# .get() returns null for the bools themselves, so they're never skipped
			if _values.get(prop_name + "/use_current_as_" + field, false):
				continue
			var key: String = prop_name + "/" + field
			list.append({
				"name": PREFIX + key,
				"type": _type_of(key),
				"usage": PROPERTY_USAGE_EDITOR,
			})
	return list


## Returns the default variable for any given type. [br][br]
## This is fully AI but it does some black magic don't touch it.
func _default_for(type: Variant.Type) -> Variant:
	if type == TYPE_OBJECT:
		return null
	# resizing a typed array fills it with that type's default
	var holder : Array = Array([], type, &"", null)
	holder.resize(1)
	return holder[0]


#region Default Variable Reset
func _property_can_revert(property: StringName) -> bool:
	return property.begins_with(PREFIX) and _values.has(String(property).trim_prefix(PREFIX))


func _property_get_revert(property: StringName) -> Variant:
	return _default_for(_type_of(String(property).trim_prefix(PREFIX)))
#endregion


#region Editor Access Functions
func _get(property: StringName) -> Variant:
	if not property.begins_with(PREFIX):
		return null
	var key := String(property).trim_prefix(PREFIX)
	if _values.has(key):
		return _values[key]
	if _types.has(key.get_base_dir()):
		return _default_for(_type_of(key))
	return null


func _set(property: StringName, value: Variant) -> bool:
	if not property.begins_with(PREFIX):
		return false
	var key := String(property).trim_prefix(PREFIX)
	_values[key] = value
	if key.get_file().begins_with("use_current_as"):
		notify_property_list_changed()  # show or hide the matching row
	return true
#endregion


func _type_of(key: String) -> Variant.Type:
	if key.get_file().begins_with("use_current_as"):
		return TYPE_BOOL
	return _types[key.get_base_dir()]


func get_start_value(prop_name: String) -> Variant:
	return _endpoint(prop_name, "start")


func get_end_value(prop_name: String) -> Variant:
	return _endpoint(prop_name, "end")


func _endpoint(prop_name: String, field: String) -> Variant:
	if _values[prop_name + "/use_current_as_" + field]:
		return target.get_indexed(NodePath(prop_name))
	return _values[prop_name + "/" + field]


func _get_configuration_warnings() -> PackedStringArray:
	var warnings : PackedStringArray = []
	
	if use_custom_curve:
		if transition_curve == null:
			warnings.append("No transition curve!")
		if transition_curve != null and transition_curve.get_point_position(0) != Vector2(0.0, 0.0):
			warnings.append("Curve's first point needs to start at (0.0, 0.0)!")
		if transition_curve != null and transition_curve.get_point_position(transition_curve.point_count - 1) != Vector2(1.0, 1.0):
			warnings.append("Curve's last point needs to end at (1.0, 1.0)!")
	#TODO: update warning when changing points value
	return warnings



func _validate_property(property: Dictionary) -> void:
	super(property)
	if not use_custom_curve:
		match property.name:
			"transition_curve":
				property.usage &= ~PROPERTY_USAGE_EDITOR
	else:
		match property.name:
			"trans_type":
				property.usage &= ~PROPERTY_USAGE_EDITOR
				trans_type = Tween.TransitionType.TRANS_LINEAR
			"ease_type":
				property.usage &= ~PROPERTY_USAGE_EDITOR
				ease_type = Tween.EaseType.EASE_IN

#endregion

## This is what you actually want to use is code
func tween_property() -> void:
	_reset_tween()
	
	for prop_name: String in _types:
		var start: Variant = get_start_value(prop_name)
		var end: Variant = get_end_value(prop_name)
		
		if start == end: continue
		
		if !use_custom_curve:
			tween.tween_property(
				target,
				prop_name,
				end,
				tween_duration
				).from(start)
		else:
			# Set the starting value
			target.set(prop_name, start)
			
			# Tween along the curve and lerp towards the sampled point
			tween.tween_method(
				func (progress : float): # DON'T WORRY ABOUT IT JUST PASSES IN PROGRESS -> PROGRESS IS A NUMBER FROM THE MIN TO MAX VALUES
					var curve_progress : float = transition_curve.sample_baked(progress)
					target.set(prop_name, lerp(start, end, curve_progress))
					,
				transition_curve.min_domain,
				transition_curve.max_domain,
				tween_duration
			)


## This function resets and creates a new tween with all given parameters:
## [member trans_type], [member ease_type].
func _reset_tween() -> void:
	# If there is a current tween, abort it
	if tween:
		tween.kill()
	# Setup the new tween
	_setup_tween()


## Creates the tween with the [member ease_type], [member trans_type] and
## allow for tweening to be done simultaneously.
func _setup_tween() -> void:
	tween = create_tween().set_ease(ease_type).set_trans(trans_type).set_parallel(true)
	tween.finished.connect(tween_finished.emit)


## Kill the [member tween] if a [member tween] exists
func _stop_tween() -> void:
	if tween:
		tween.kill()


## Kill a tween if it is empty to prevent giving an error.
func _kill_empty_tween() -> void:
	if !tween.has_tweeners():
		_stop_tween()


## Returns if a curve is valid. [br]
## A curve is valid of it has points at the min and max of the curve, so the whole curve can be traversed.
func curve_is_valid() -> bool:
	# Is there ever a damn curve
	if !transition_curve:
		printerr("%s: No curve assigned to %s, and attempted to run." % [self, self.name])
		return false
	# Check if the first point is at the min of the curve
	if transition_curve.get_point_position(0) != Vector2(0.0, 0.0):
		printerr("%s: Tween Curve first point is not (0.0, 0.0) %s" % [self, self.name])
		return false
	# Check if the last point is at the max of the curve
	if transition_curve.get_point_position(transition_curve.point_count - 1) != Vector2(1.0, 1.0):
		printerr("%s: Tween Curve last point is not (1.0, 1.0) %s" % [self, self.name])
		return false
	
	return true


func _set_reset_properties() -> void:
	if target == null:
		return
	for prop_name: String in _types:
		_values[prop_name + "/reset"] = target.get_indexed(NodePath(prop_name))
	notify_property_list_changed()
	# a tool button doesn't flag the scene as changed by itself
	if Engine.is_editor_hint():
		Engine.get_singleton("EditorInterface").mark_scene_as_unsaved()


func _reset_properties() -> void:
	_stop_tween()
	if target == null:
		return
	for prop_name: String in _types:
		var key: String = prop_name + "/reset"
		if _values.has(key):
			target.set_indexed(NodePath(prop_name), _values[key])


## Returns a boolean if any errors were found, and gives an error pointing to the issue.
func _has_errors() -> bool:
	# If there is no node, that shit will NOT work
	if !target:
		printerr("%s: No node assigned to %s, and attempted to run." % [self, self.name])
		return true
	
	if use_custom_curve and !curve_is_valid():
		return true
	
	return false
