class_name Property extends RefCounted
## This is a typesafe wrapper around the property [Dictionary] entries returned by methods such as
## [method Object.get_property_list] and [method Script.get_script_property_list]. It allows a
## property's data to be read through typed members instead of string keys. [br][br]
## To collect properties, use [method get_script_properties] or [method get_builtin_properties].
## To order the result, use [method sort_properties_custom_first]
##
## [codeblock]
## var props : Array[Property] = Property.get_script_properties(node.get_script() as Script)
## Property.sort_properties_custom_first(props)
## [/codeblock]


## The identifier of the property as declared on its object. This is the string to pass into
## [method Object.get] and [method Object.set]
var name : String

## The class or enum name tied to the property. This mirrors the [code]class_name[/code] dictionary
## key, and is spelled differently because [code]class_name[/code] is a reserved keyword [br][br]
## NOTE: This is empty for most builtin types
var classname : StringName

## The [enum Variant.Type] of the value held by the property [br][br]
## NOTE: Untyped and [Variant] properties report [constant @GlobalScope.TYPE_NIL]
var type : Variant.Type

## The [enum PropertyHint] telling the inspector how the property should be edited,
## such as with a range slider or a dropdown
var hint : PropertyHint

## Extra data for [member hint]. The format depends on the hint in use, e.g. [code]"0,100,1"[/code]
## for [constant @GlobalScope.PROPERTY_HINT_RANGE]
var hint_string : String

## A bitfield of [enum PropertyUsageFlags] describing how the engine treats the property [br][br]
## NOTE: Flags are usually combined, so test for one with [code]&[/code] and not [code]==[/code]
var usage : PropertyUsageFlags


#region constructors
## Populates the members from [param dict]. Missing keys fall back to empty or zero values [br][br]
## NOTE: Prefer [method from_dict] for unverified input, as it validates the keys first
func _init(dict : Dictionary) -> void:
	name = dict.get("name", "") as String
	classname = dict.get("class_name", "")
	type = dict.get("type", 0)
	hint = dict.get("hint", 0)
	hint_string = dict.get("hint_string", "")
	usage = dict.get("usage", 0)


## Returns a new [Property] built from [param dict] [br][br]
## If any of the expected keys are missing, this pushes a warning and returns [code]null[/code]
static func from_dict(dict : Dictionary) -> Property:
	if !dict.has_all(["name", "class_name", "type", "hint", "hint_string", "usage"]):
		push_warning("%s: Property does not have one or more values set up.\n%s" % ["Property", dict])
		return null
	return Property.new(dict)


## Converts the raw dictionaries in [param unsafe_props] into typed [Property] objects [br][br]
## NOTE: Invalid entries are skipped, so the result may be shorter than the input
static func pack_as_typesafe(unsafe_props: Array[Dictionary]) -> Array[Property]:
	var safe_props: Array[Property] = []
	for dict in unsafe_props:
		var new_prop : Property = from_dict(dict)
		if new_prop == null:
			continue
		safe_props.append(new_prop)
	return safe_props
#endregion


#region getters
## Returns the member variables declared by [param script] and its base scripts, both exported
## and non-exported [br][br]
## Returns an empty array if [param script] is [code]null[/code]
static func get_script_properties(script : Script) -> Array[Property]:
	if script == null:
		return []
	
	var arr : Array[Property] = []
	for property in pack_as_typesafe(script.get_script_property_list()):
		# drops category and group entries, which only affect inspector layout
		if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			arr.append(property)
	
	return arr


## Returns the properties of [param source] that are visible in the inspector, as flagged by
## [constant @GlobalScope.PROPERTY_USAGE_EDITOR] [br][br]
## NOTE: Exported script variables carry this flag too, so they appear both here and in
## [method get_script_properties]. De-duplicate by [member name] when merging the two [br][br]
## NOTE: [param source] must not be [code]null[/code]
static func get_builtin_properties(source : Node) -> Array[Property]:
	var arr : Array[Property] = []
	
	for property in pack_as_typesafe(source.get_property_list()):
		if (property.usage & PROPERTY_USAGE_EDITOR):
			arr.append(property)
	
	return arr
#endregion


#region sort/filter helpers
## Returns true if [param p] is declared in a script and hidden from the inspector
static func _is_script_var(p: Property) -> bool:
	return (p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0 and (p.usage & PROPERTY_USAGE_EDITOR) == 0


## Returns true if [param p] is declared in a script and shown in the inspector
static func _is_exported_var(p: Property) -> bool:
	return (p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE) != 0 and (p.usage & PROPERTY_USAGE_EDITOR) != 0


## Returns true only when [param a] is a hidden script variable and [param b] is not [br][br]
## NOTE: A false result can mean that [param b] goes first OR that the two are tied
static func _sort_script_vars_first(a: Property, b: Property) -> bool:
	return _is_script_var(a) and not _is_script_var(b)


## Returns true only when [param a] is an exported script variable and [param b] is not [br][br]
## NOTE: A false result can mean that [param b] goes first OR that the two are tied
static func _sort_exported_vars_first(a: Property, b: Property) -> bool:
	return _is_exported_var(a) and not _is_exported_var(b)


## Sorts [param props] in place into the groups below. Each group is ordered by [member name]
## using a natural, case-insensitive comparison [br][br]
## 1. Non-exported script variables [br]
## 2. Exported script variables [br]
## 3. All other properties
static func sort_properties_custom_first(props: Array[Property]) -> void:
	props.sort_custom(func(a: Property, b: Property) -> bool:
		# each rule is checked in both directions, so that "b goes first" is not
		# mistaken for a tie and handed down to the next rule
		if _sort_script_vars_first(a, b): return true
		if _sort_script_vars_first(b, a): return false
		if _sort_exported_vars_first(a, b): return true
		if _sort_exported_vars_first(b, a): return false
		# sort alphabetical if 100% matched
		return a.name.naturalnocasecmp_to(b.name) < 0
	)
#endregion
