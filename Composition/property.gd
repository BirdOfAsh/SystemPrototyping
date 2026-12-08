class_name Property

var name : String
var classname : StringName
var type : Variant.Type
var hint : PropertyHint
var hint_string : String
var usage : PropertyUsageFlags


func _init(dict : Dictionary) -> void:
	name = dict.get("name", "") as String
	classname = dict.get("class_name", "")
	type = dict.get("type", 0)
	hint = dict.get("hint", 0)
	hint_string = dict.get("hint_string", "")
	usage = dict.get("usage", 0)


static func from_dict(dict : Dictionary) -> Property:
	if !dict.has_all(["name", "class_name", "type", "hint", "hint_string", "usage"]):
		push_warning("%s: Property does not have one or more values set up.\n%s" % ["Property", dict])
		return null
	return Property.new(dict)



static func pack_as_typesafe(unsafe_props: Array[Dictionary]) -> Array[Property]:
	var safe_props: Array[Property] = []
	for dict in unsafe_props:
		var new_prop : Property = from_dict(dict)
		if new_prop == null:
			continue
		safe_props.append(new_prop)
	return safe_props


static func get_script_properties(script : Script) -> Array[Property]:
	if script == null:
		return []
	
	var arr : Array[Property] = []
	for property in pack_as_typesafe(script.get_script_property_list()):
		if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			arr.append(property)
	
	return arr


static func get_builtin_properties(source : Node) -> Array[Property]:
	var arr : Array[Property] = []
	
	for property in pack_as_typesafe(source.get_property_list()):
		if (property.usage & PROPERTY_USAGE_EDITOR):
			arr.append(property)
	
	return arr


#region sort/filter helpers
## Returns true if property is declared in the script, hidden from the inspector.
static func _is_script_var(p: Property) -> bool:
	return (p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0 and (p.usage & PROPERTY_USAGE_EDITOR) == 0


## Returns true is property is declared in the script, shown in the inspector.
static func _is_exported_var(p: Property) -> bool:
	return (p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0 and (p.usage & PROPERTY_USAGE_EDITOR) != 0


static func _sort_script_vars_first(a: Property, b: Property) -> bool:
	return _is_script_var(a) and not _is_script_var(b)


static func _sort_exported_vars_first(a: Property, b: Property) -> bool:
	return _is_exported_var(a) and not _is_exported_var(b)


static func sort_properties_custom_first(props: Array[Property]) -> void:
	props.sort_custom(func(a: Property, b: Property) -> bool:
		if _sort_script_vars_first(a, b): return true
		if _sort_script_vars_first(b, a): return false
		if _sort_exported_vars_first(a, b): return true
		if _sort_exported_vars_first(b, a): return false
		# sort alphabetical if 100% matched
		return a.name.naturalnocasecmp_to(b.name) < 0
	)
#endregion
