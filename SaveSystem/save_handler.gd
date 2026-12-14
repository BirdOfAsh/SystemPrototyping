@tool
class_name SaveHandler extends PropertyPickerComponent


func _assign_owner(_owner_node: Node) -> void:
	pass


## Writes [param data] onto [member target] from valid [member selected_property_names] [br][br]
## 
## NOTE: If [param data] has values that correspond to a property on [member target],
## but [member selected_property_names] does not contain the property name,
## the property [u]IS NOT LOADED[/u]
func load_data(data : Dictionary) -> void:
	for property_name in selected_property_names:
		if !data.has(property_name):
			continue
		if target.get(property_name) is Object:
			continue
		var value : Variant = JSON.to_native(data.get(property_name))
		target.set(property_name, value)


## Returns the [member selected_property_names] of [member target] as a JSON safe [Dictionary]
func get_data() -> Dictionary[String, Variant]:
	var data : Dictionary[String, Variant] = {}
	
	for property in selected_properties:
		var value : Variant = target.get(property.name)
		if value is Object:
			continue
		data.set(property.name, JSON.from_native(value))
	
	return data
