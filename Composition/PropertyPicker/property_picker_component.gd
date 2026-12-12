@tool
class_name PropertyPickerComponent extends Node
## This is an extension of the [BaseComponent] class that allows for a component to be able to
## pick builtin, exported, and custom-defined properties off of a [Node] object. [br][br]
## To use the properties picked from a target, access [member selected_properties] 
## or [member selected_property_objs]


## This is an enum mapping to common [enum Variant.Type] values that we may want to save [br][br]
## If a value is not technically a type under [enum SearchFilter], it can still be saved!
enum SearchFilter {
	NONE = 0,
	BOOLS = TYPE_BOOL,
	INTS = TYPE_INT,
	FLOATS = TYPE_FLOAT,
	STRING = TYPE_STRING,
	STRING_NAME = TYPE_STRING_NAME,
	DICT = TYPE_DICTIONARY,
	COLOR = TYPE_COLOR,
	ARRAYS = TYPE_ARRAY,
	VECTOR2 = TYPE_VECTOR2,
	VECTOR3 = TYPE_VECTOR3,
	VECTOR4 = TYPE_VECTOR4,
	CUSTOM_CLASSES = TYPE_OBJECT,
}


## This is the target to pick properties from. When you set [member target] to a node, you will
## be able to populate the values under [member selected_properties] with valid strings
## representing the properties built in to and defined in the object stored under [member target]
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


## [member search_filter] filters down the selectable options when populating 
## [member selected_properties] to create a more readable and easily selectable format [br][br]
## NOTE: Setting [member search_filter] does NOT clear the other properties already set in the arr
@export var search_filter: SearchFilter = SearchFilter.NONE:
	set(value):
		search_filter = value
		search_filter_changed.emit(search_filter)
		_refresh_selected_properties()


## This is the array of properties names as strings selected from the [member target] [br][br]
## If you need more data about the selected properties, access [member selected_property_objs] to
## get access to an array of [Property] objects containing the full description of the selected property
## names, types, and usages [br][br]
## NOTE: This arr may contain empty or null values! 
## Try cleaning the array with [method Utils.filter_empty_string_values]:
## 
## [codeblock]
## var cleaned_arr : Array[String] = property_picker.selected_properties.filter(Utils.filter_empty_string_values)
## [/codeblock]
@export var selected_properties: Array[String] = []:
	set(value):
		if !Utils.string_array_content_is_equivalent(selected_properties, value):
			selected_properties_changed.emit(value)
		selected_properties = value
		_refresh_selected_property_objs()

## This is the array of properties as [Property] objects, containing data for the property's class, name, 
## usage hints, etc. Look more at the [Property] class for more information
var selected_property_objs : Array[Property] = []:
	set(value):
		selected_property_objs = value
		selected_property_objs_changed.emit(selected_property_objs)

## Emits upon a TRUE change to [member selected_properties]. [br][br]
## NOTE: Adding or removing empty elements to the arr does not trigger this signal
signal selected_properties_changed(value : Array[String])
signal search_filter_changed(value : SearchFilter) ## Emits upon [member search_filter] changing in value
signal target_changed(value : Node) ## Emits upon [member target] pointing to a different target
signal selected_property_objs_changed(value : Array[Property]) ## Emits upon [member selected_property_objs] updating

func _ready() -> void:
	_refresh_selected_properties()
	
	# editor-only stuff
	if Engine.is_editor_hint():
		# sets the target to the parent as default, if no other val already exists
		if get_parent() != null:
			target = get_parent()


## This function updates the value of [member selected_property_objs] from the values the user selected
## in the [member selected_properties] export array
func _refresh_selected_property_objs() -> void:
	# de-dupe properties by name, each should be unique by nature of being a valid property,
	# so we keep track of previously seen names to be safe [doing a dict has check is avg O(1)!]
	var seen : Dictionary[String, bool] = {}
	
	selected_property_objs.clear()
	
	for property_obj in _get_sorted_properties():
		if !selected_properties.has(property_obj.name):
			continue
		if selected_property_objs.has(property_obj):
			continue
		if seen.has(property_obj.name):
			continue
		seen.set(property_obj.name, true)
		selected_property_objs.append(property_obj)


## Revalidates and refreshes the values held under [member selected_properties] [br][br]
## NOTE: Selecting a property named [code]custom_var[/code] and then later changing
## the name to [code]different_var[/code] will [u]UNSET[/u] the [code]custom_var[/code] element
## under [member selected_properties]
func _refresh_selected_properties() -> void:
	if !target:
		selected_properties.clear()
		selected_property_objs.clear()
		notify_property_list_changed()
		return
	
	var property_names : PackedStringArray = _get_sorted_property_names()
	
	for i in selected_properties.size():
		if selected_properties[i] not in property_names:
			selected_properties[i] = ""
	
	_refresh_selected_property_objs()
	notify_property_list_changed()

#region getters
## Returns a list of property names collected from [member target] [br][br]
## [param apply_filter] defines whether the list of properties is filtered down by [member search_filter]
func _get_sorted_property_names(apply_filter: bool = false) -> PackedStringArray:
	if target == null:
		return PackedStringArray()
	
	var property_names : PackedStringArray = PackedStringArray()
	var props : Array[Property] = _get_sorted_properties()
	
	if apply_filter: 
		props = props.filter(_filter_by_search_choice) as Array[Property]
	
	for prop in props:
		property_names.append(prop.name)
	
	return property_names


## Returns a list of typesafe [Property] objects populated from the properties from [member target]
func _get_sorted_properties() -> Array[Property]:
	if target == null:
		return []
	var properties : Array[Property] = []
	var seen : Dictionary[String, bool] = {}
	
	var script_properties : Array[Property] = Property.get_script_properties(target.get_script() as Script)
	var builtin_properties : Array[Property] = Property.get_builtin_properties(target)
	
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
	
	Property.sort_properties_custom_first(properties)
	
	return properties
#endregion


## Overridden builtin function that sets [member selected_properties] and validates that properties
## under the arr still exist
func _validate_property(property: Dictionary) -> void:
	if property.name == "selected_properties":
		var property_names : PackedStringArray = _get_sorted_property_names(true)
		property.hint = PROPERTY_HINT_TYPE_STRING
		property.hint_string = "%d/%d:%s" % [TYPE_STRING, PROPERTY_HINT_ENUM, ",".join(property_names)]


## Filter helper for filtering out [Property] objects by [member search_filter] options
func _filter_by_search_choice(prop: Property) -> bool:
	return search_filter == SearchFilter.NONE or prop.type == search_filter
