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
			Utils.disconnect_safely(target.script_changed, _refresh_selected_properties)
			Utils.disconnect_safely(target.property_list_changed, _refresh_selected_properties)
		if target != value:
			target = value
			target_changed.emit(value)
		if target:
			Utils.connect_safely(target.script_changed, _refresh_selected_properties)
			Utils.connect_safely(target.property_list_changed, _refresh_selected_properties)
		else:
			selected_properties.clear()
		
		_refresh_selected_properties()


@export var search_filter: SearchFilter = SearchFilter.NONE:
	set(value):
		search_filter = value
		search_filter_changed.emit(search_filter)
		_refresh_selected_properties()

@export var selected_properties: Array[String] = []:
	set(value):
		if !Utils.string_array_content_is_equivalent(selected_properties, value):
			selected_properties_changed.emit(value)
		selected_properties = value


signal selected_properties_changed(value : Array[String])
signal search_filter_changed(value : SearchFilter)
signal target_changed(value : Node)


func _process(delta: float) -> void:
	var dict : Dictionary = {}
	for property in selected_properties:
		dict.set(property, target.get(property))



func _ready() -> void:
	_refresh_selected_properties()
	
	## editor-only stuff
	if !Engine.is_editor_hint():
		if get_parent() != null:
			target = get_parent()


func _get_sorted_property_names(apply_filter: bool = false) -> PackedStringArray:
	if target == null:
		return PackedStringArray()
	
	var property_names := PackedStringArray()
	var props : Array[Property] = _get_properties()
	
	Property.sort_properties_custom_first(props)
	
	if apply_filter: 
		props = props.filter(_filter_by_search_choice) as Array[Property]
	
	for prop in props:
		property_names.append(prop.name)
	
	return property_names


func _get_properties() -> Array[Property]:
	var properties : Array[Property] = []
	var seen : Dictionary[String, bool] = {}
	
	var script_properties = Property.get_script_properties(target.get_script())
	var builtin_properties = Property.get_builtin_properties(target)
	
	# noting which script properties we know about
	for script_prop in script_properties:
		seen.set(script_prop.name, true)
	
	# eliminating duplicates from builtin properties
	for builtin_prop in builtin_properties:
		if !seen.has(builtin_prop.name):
			continue
		builtin_properties.erase(builtin_prop)
	
	# combine arrays, putting script props over builtin props
	properties.append_array(script_properties)
	properties.append_array(builtin_properties)
	
	return properties


## Revalidates and refreshes the 
func _refresh_selected_properties() -> void:
	if !target:
		notify_property_list_changed()
		return
	
	var property_names : PackedStringArray = _get_sorted_property_names()
	
	for i in selected_properties.size():
		if selected_properties[i] != "" and selected_properties[i] not in property_names:
			selected_properties[i] = ""
	
	notify_property_list_changed()


func _validate_property(property: Dictionary) -> void:
	if property.name == "selected_properties":
		property.hint = PROPERTY_HINT_TYPE_STRING
		property.hint_string = "%d/%d:%s" % [TYPE_STRING, PROPERTY_HINT_ENUM, ",".join(_get_sorted_property_names(true))]


func _filter_by_search_choice(prop: Property) -> bool:
	return search_filter == SearchFilter.NONE or prop.type == search_filter
