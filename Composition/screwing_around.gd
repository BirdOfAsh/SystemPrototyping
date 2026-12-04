@tool
class_name ScrewingAround extends BaseComponent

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
		_disconnect_target_signals()
		target = value
		_connect_target_signals()
		if not target:
			selected_properties.clear()
		_revalidate()

@export var search_filter: SearchFilter = SearchFilter.NONE:
	set(value):
		search_filter = value
		_revalidate()

@export var selected_properties: Array[String] = []


func _ready() -> void:
	_revalidate()


func _validate_property(property: Dictionary) -> void:
	if property.name != "selected_properties":
		return
	var enum_options := ",".join(_get_dropdown_names())
	property.hint = PROPERTY_HINT_TYPE_STRING
	property.hint_string = "%d/%d:%s" % [TYPE_STRING, PROPERTY_HINT_ENUM, enum_options]


#region signals
func _connect_target_signals() -> void:
	if not target:
		return
	Utils.connect_safely(target.script_changed, _revalidate)
	Utils.connect_safely(target.property_list_changed, _revalidate)


func _disconnect_target_signals() -> void:
	if not target:
		return
	Utils.disconnect_safely(target.script_changed, _revalidate)
	Utils.disconnect_safely(target.property_list_changed, _revalidate)
#endregion


#region validation
func _revalidate() -> void:
	if target:
		_clear_invalid_selections()
	notify_property_list_changed()


# Deliberately ignores search_filter, so changing the filter never clears
# existing selections.
func _clear_invalid_selections() -> void:
	var valid_names := _names_of(_collect_properties())
	for i in selected_properties.size():
		if selected_properties[i] not in valid_names:
			selected_properties[i] = ""
#endregion


#region dropdown
func _get_dropdown_names() -> PackedStringArray:
	var props := _sort_properties(_collect_properties())
	return _names_of(props.filter(_matches_filter))


func _matches_filter(prop: Property) -> bool:
	return search_filter == SearchFilter.NONE or prop.type == search_filter
#endregion


#region property collection
# Script vars come from the Script resource, because the instance's property
# list doesn't carry PROPERTY_USAGE_SCRIPT_VARIABLE in the editor.
func _collect_properties() -> Array[Property]:
	if not target:
		return []

	var script_vars := _get_script_variables()
	var script_var_names := _names_of(script_vars)

	var result: Array[Property] = []
	result.append_array(script_vars)
	for p in _get_editor_properties():
		if p.name not in script_var_names:
			result.append(p)
	return result


func _get_script_variables() -> Array[Property]:
	var script: Script = target.get_script()
	if not script:
		return []
	var props := pack_properties_as_typesafe(script.get_script_property_list())
	return _filter_by_usage(props, PROPERTY_USAGE_SCRIPT_VARIABLE)


func _get_editor_properties() -> Array[Property]:
	var props := pack_properties_as_typesafe(target.get_property_list())
	return _filter_by_usage(props, PROPERTY_USAGE_EDITOR)


func _filter_by_usage(props: Array[Property], usage_flag: int) -> Array[Property]:
	var result: Array[Property] = []
	for p in props:
		if _has_usage(p, usage_flag):
			result.append(p)
	return result


func pack_properties_as_typesafe(unsafe_props: Array) -> Array[Property]:
	var safe_props: Array[Property] = []
	for dict in unsafe_props:
		var prop: Property = Property.from_dict(dict)
		if prop:
			safe_props.append(prop)
	return safe_props
#endregion


#region sorting
# Order: hidden script vars, exported script vars, everything else.
# Original order is preserved within each group.
func _sort_properties(props: Array[Property]) -> Array[Property]:
	var hidden_vars: Array[Property] = []
	var exported_vars: Array[Property] = []
	var others: Array[Property] = []

	for p in props:
		if _is_hidden_script_var(p):
			hidden_vars.append(p)
		elif _is_exported_var(p):
			exported_vars.append(p)
		else:
			others.append(p)

	var result: Array[Property] = []
	result.append_array(hidden_vars)
	result.append_array(exported_vars)
	result.append_array(others)
	return result


# Declared in the script, hidden from the inspector.
func _is_hidden_script_var(p: Property) -> bool:
	return _has_usage(p, PROPERTY_USAGE_SCRIPT_VARIABLE) and not _has_usage(p, PROPERTY_USAGE_EDITOR)


# Declared in the script, shown in the inspector.
func _is_exported_var(p: Property) -> bool:
	return _has_usage(p, PROPERTY_USAGE_SCRIPT_VARIABLE) and _has_usage(p, PROPERTY_USAGE_EDITOR)
#endregion


#region shared helpers
func _has_usage(prop: Property, usage_flag: int) -> bool:
	return (prop.usage & usage_flag) != 0


func _names_of(props: Array) -> PackedStringArray:
	var names := PackedStringArray()
	for p in props:
		names.append(p.name)
	return names
#endregion
