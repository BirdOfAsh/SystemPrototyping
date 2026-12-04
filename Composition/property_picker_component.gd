@tool
class_name PropertyPickerComponent extends BaseComponent

enum SearchFilter {
	NONE = 1,
	BOOLS = 1 << TYPE_BOOL,
	INTS = 1 << TYPE_INT,
	FLOATS = 1 << TYPE_FLOAT,
	STRINGS = 1 << TYPE_STRING,
	ARRAYS = 1 << TYPE_ARRAY,
	CUSTOM_CLASSES = 1 << TYPE_OBJECT,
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


@export var search_filter : SearchFilter = SearchFilter.NONE
@export var selected_properties: Array[String] = []


func _ready() -> void:
	_revalidate()


func _type_allowed(type: int) -> bool:
	return search_filter & (1 << type) != 0


func _get_valid_names() -> PackedStringArray:
	if not target:
		return PackedStringArray()
	
	# track script (custom made) and editor vars (default properties) separately
	# so that we can sort custom defined editor vars to the top
	var script_vars := PackedStringArray()
	var editor_vars := PackedStringArray()
	
	var script: Script = target.get_script()
	
	if script:
		for property in script.get_script_property_list():
			# bitwise comparison for the usage flag against the PropertyUsageFlag
			if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
				script_vars.append(property.name)
	
	for property in target.get_property_list():
		# bitwise comparison for the usage flag against the PropertyUsageFlag
		if (property.usage & PROPERTY_USAGE_EDITOR) and !script_vars.has(property.name):
			editor_vars.append(property.name)
	
	script_vars.append_array(editor_vars)
	return script_vars


func _revalidate() -> void:
	if !target:
		notify_property_list_changed()
		return
	
	var valid : PackedStringArray = _get_valid_names()
	for i in selected_properties.size():
		if selected_properties[i] != "" and selected_properties[i] not in valid:
				selected_properties[i] = ""
	
	notify_property_list_changed()


func _validate_property(property: Dictionary) -> void:
	if property.name == "selected_properties":
		property.hint = PROPERTY_HINT_TYPE_STRING
		property.hint_string = "%d/%d:%s" % [TYPE_STRING, PROPERTY_HINT_ENUM, ",".join(_get_valid_names())]
