@tool
class_name PropertyPickerComponent extends BaseComponent

enum SearchFilter {
	NONE = 0,
	BOOLS = TYPE_BOOL,
	INTS = TYPE_INT,
	FLOATS = TYPE_FLOAT,
	STRINGS = TYPE_STRING,
	ARRAYS = TYPE_ARRAY,
	VECTOR2 = TYPE_VECTOR2,
	VECTOR3 = TYPE_VECTOR3,
	VECTOR4 = TYPE_VECTOR4,
	COLOR = TYPE_COLOR,
	CUSTOM_CLASSES = TYPE_OBJECT,
}

@export var target: Node:
	set(value):
		if target:
			Utils.disconnect_safely(target.script_changed, _revalidate)
			Utils.disconnect_safely(target.property_list_changed, _revalidate)
		target = value
		if target:
			Utils.connect_safely(target.script_changed, _revalidate)
			Utils.connect_safely(target.property_list_changed, _revalidate)
		else:
			selected_properties.clear()
		_revalidate()


@export var search_filter: SearchFilter = SearchFilter.NONE:
	set(value):
		search_filter = value
		_revalidate()

@export var selected_properties: Array[String] = []


func _ready() -> void:
	_revalidate()
	
	## editor-only stuff
	if !Engine.is_editor_hint():
		if get_parent() != null:
			target = get_parent()


# apply_filter is for the dropdown display only. Validation calls this without
# it so that changing the filter never clears existing selections.
func _get_valid_properties(apply_filter: bool = false) -> PackedStringArray:
	if target == null:
		return PackedStringArray()
	
	var property_names := PackedStringArray()
	var props : Array[Property] = _collect_properties()
	
	_sort_properties(props)
	if apply_filter: 
		props = props.filter(_filter_by_search_choice)
	
	for prop in props:
		property_names.append(prop.name)
	
	return property_names


# Script vars come from the Script resource, because the instance's property
# list doesn't carry PROPERTY_USAGE_SCRIPT_VARIABLE in the editor.
func _collect_properties() -> Array[Property]:
	var result: Array[Property] = []
	var seen := {}
	
	var script: Script = target.get_script()
	if script:
		for property in pack_properties_as_typesafe(script.get_script_property_list()):
			if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
				result.append(property)
				seen[property.name] = true
	
	for property in pack_properties_as_typesafe(target.get_property_list()):
		if (property.usage & PROPERTY_USAGE_EDITOR) and not seen.has(property.name):
			result.append(property)
	
	return result


func _revalidate() -> void:
	if !target:
		notify_property_list_changed()
		return
	
	var valid: PackedStringArray = _get_valid_properties()
	for i in selected_properties.size():
		if selected_properties[i] != "" and selected_properties[i] not in valid:
			selected_properties[i] = ""
	
	notify_property_list_changed()


func _validate_property(property: Dictionary) -> void:
	if property.name == "selected_properties":
		property.hint = PROPERTY_HINT_TYPE_STRING
		property.hint_string = "%d/%d:%s" % [TYPE_STRING, PROPERTY_HINT_ENUM, ",".join(_get_valid_properties(true))]


func pack_properties_as_typesafe(unsafe_props: Array) -> Array[Property]:
	var safe_props: Array[Property] = []
	for dict in unsafe_props:
		var new_prop : Property = Property.from_dict(dict)
		if new_prop == null:
			continue
		safe_props.append(new_prop)
	return safe_props


func _matches_filter(type: int) -> bool:
	return search_filter == SearchFilter.NONE or type == search_filter


func _filter_by_search_choice(prop: Property) -> bool:
	return _matches_filter(prop.type)


#region sort helpers
# Declared in the script, hidden from the inspector.
func _is_script_var(p: Property) -> bool:
	return (p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0 and (p.usage & PROPERTY_USAGE_EDITOR) == 0


# Declared in the script, shown in the inspector.
func _is_exported_var(p: Property) -> bool:
	return (p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0 and (p.usage & PROPERTY_USAGE_EDITOR) != 0


func _sort_script_vars_first(a: Property, b: Property) -> bool:
	return _is_script_var(a) and not _is_script_var(b)


func _sort_exported_vars_first(a: Property, b: Property) -> bool:
	return _is_exported_var(a) and not _is_exported_var(b)


func _sort_properties(props: Array[Property]) -> void:
	# sort_custom isn't stable, so ties are broken by the original index.
	var original_index := {}
	for i in props.size():
		original_index[props[i]] = i
	
	props.sort_custom(func(a: Property, b: Property) -> bool:
		if _sort_script_vars_first(a, b): return true
		if _sort_script_vars_first(b, a): return false
		if _sort_exported_vars_first(a, b): return true
		if _sort_exported_vars_first(b, a): return false
		return original_index[a] < original_index[b]
	)
#endregion
