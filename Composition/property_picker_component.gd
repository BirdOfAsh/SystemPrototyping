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


# apply_filter is for the dropdown display only. Validation calls this without
# it so that changing the filter never clears existing selections.
func _get_valid_properties(apply_filter: bool = false) -> PackedStringArray:
	if not target:
		return PackedStringArray()
	
	# track script (custom made) and editor vars (default properties) separately
	# so that we can sort custom defined editor vars to the top
	var script_vars : PackedStringArray = PackedStringArray()
	var editor_vars : PackedStringArray = PackedStringArray()
	
	var script: Script = target.get_script()
	
	if script:
		for property in script.get_script_property_list():
			# bitwise comparison for the usage flag against the PropertyUsageFlag
			if not (property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE):
				continue
			if apply_filter and not _matches_filter(property.type):
				continue
			script_vars.append(property.name)

	for property in target.get_property_list():
		# bitwise comparison for the usage flag against the PropertyUsageFlag
		if not (property.usage & PROPERTY_USAGE_EDITOR) or script_vars.has(property.name):
			continue
		if apply_filter and not _matches_filter(property.type):
			continue
		editor_vars.append(property.name)
	
	script_vars.append_array(editor_vars)
	
	return script_vars


func _revalidate() -> void:
	if !target:
		notify_property_list_changed()
		return
	
	var valid : PackedStringArray = _get_valid_properties()
	for i in selected_properties.size():
		if selected_properties[i] != "" and selected_properties[i] not in valid:
			selected_properties[i] = ""
	
	notify_property_list_changed()


func _validate_property(property: Dictionary) -> void:
	if property.name == "selected_properties":
		property.hint = PROPERTY_HINT_TYPE_STRING
		property.hint_string = "%d/%d:%s" % [TYPE_STRING, PROPERTY_HINT_ENUM, ",".join(_get_valid_properties(true))]


func _matches_filter(type: int) -> bool:
	return search_filter == SearchFilter.NONE or type == search_filter
