@tool
class_name SaveHandler extends PropertyPickerComponent

const GROUP : String = "SaveHandler"


## Stage that this node will load in
@export var load_stage : int = 0
@export var file_name : String = ""

func _ready() -> void:
	super()
	self.add_to_group(GROUP)
	
	if Engine.is_editor_hint():
		# sets the file_name to the target name as default, IF no other val already exists
		if file_name == "" and target != null:
			file_name = target.name


## Writes [param data] onto [member target] from valid [member selected_property_names] [br][br]
## 
## NOTE: If [param data] has values that correspond to a property on [member target],
## but [member selected_property_names] does not contain the property name,
## the property [u]IS NOT LOADED[/u]
func load_data() -> void:
	var data : Dictionary = DataBroker.get_save_data(file_name)
	for property_name in selected_property_names:
		if !data.has(property_name):
			continue
		if target.get(property_name) is Object:
			continue
		var value : Variant = JSON.to_native(data.get(property_name))
		target.set(property_name, value)
		print('set: %s to %s on %s' % [property_name, value, target.name])
	print('%s loaded' % target.name)
	print()
	await get_tree().process_frame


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
