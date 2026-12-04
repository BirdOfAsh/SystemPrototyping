class_name Property

var name : String
var classname : StringName
var type : Variant.Type
var hint : PropertyHint
var hint_string : String
var usage : PropertyUsageFlags


static func from_dict(dict : Dictionary) -> Property:
	if !dict.has_all(["name", "class_name", "type", "hint", "hint_string", "usage"]):
		push_warning("%s: Property does not have one or more values set up.\n%s" % ["Property", dict])
		return null
	return Property.new(dict)


func _init(dict : Dictionary) -> void:
	name = dict.get("name", "") as String
	classname = dict.get("class_name", "")
	type = dict.get("type", 0)
	hint = dict.get("hint", 0)
	hint_string = dict.get("hint_string", "")
	usage = dict.get("usage", 0)


static func to_arr_of_prop_names(props : Array[Property]) -> Array[String]:
	var prop_names : Array[String] = []
	for prop in props:
		prop_names.append(prop.name)
	
	return prop_names
