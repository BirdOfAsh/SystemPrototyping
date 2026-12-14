@tool
class_name SaveHandler extends PropertyPickerComponent

const GROUP : String = "SaveHandler"


@warning_ignore("unused_signal") signal loaded(node : Node)
@warning_ignore("unused_signal") signal ping_response(node : Node)

## Stage that this node will load in. Default is 0
var load_stage : int
var save_data : Dictionary


func _ready() -> void:
	super()
	self.add_to_group(GROUP)


func _on_load_request_recieved(stage : int):
	if stage == load_stage:
		ping_response.emit(target)
	else:
		ping_response.emit(null)

func _on_load_stage_started(stage : int):
	if stage == load_stage:
		load_data(save_data)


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


func _assign_owner(_owner_node: Node) -> void:
	pass
