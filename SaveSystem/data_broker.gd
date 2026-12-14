class_name DataBroker extends Node


static var current_path : String = "user://test_save_system"


func _ready() -> void:
	# stop game from immediately closing
	get_tree().auto_accept_quit = false


func _notification(what: int) -> void:
	match what:
		Node.NOTIFICATION_WM_CLOSE_REQUEST, Node.NOTIFICATION_APPLICATION_PAUSED, Node.NOTIFICATION_EXIT_TREE:
			# save data before closing
			save_game()
			# close normally
			get_tree().quit()


func save_game() -> void:
	var nodes : Array[Node] = get_tree().get_nodes_in_group(SaveHandler.GROUP)
	var save_handlers : Array[SaveHandler] = []
	for node in nodes:
		if node is not SaveHandler:
			continue
		save_handlers.append(node)
	
	
	for handler in save_handlers:
		save_data_to_file(handler.get_data(), handler.file_name)
	
	await get_tree().process_frame



static func save_data_to_file(data : Dictionary, file_name : String) -> void:
	var file_path : String = current_path + "/" + file_name + ".save"
	
	if !DirAccess.dir_exists_absolute(current_path):
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(current_path))
	
	var json_string : String = JSON.stringify(data, "\t")
	
	var file : FileAccess = FileAccess.open(file_path, FileAccess.WRITE)
	
	if file == null:
		Utils.trace_error("GameSaver: could not access file: " % [file_path])
		return 
	
	file.store_string(json_string)
	file.close()


static func get_save_data(file_name : String) -> Dictionary:
	var file_path : String = current_path + "/" + file_name + ".save"
	# checking if save data exists
	if not FileAccess.file_exists(file_path):
		return {}
	
	# Open file
	var file : FileAccess = FileAccess.open(file_path, FileAccess.READ)
	
	# Pull data from file & cloes file
	var json_string = file.get_as_text()
	file.close()
	
	# parse JSON into whatever data type exists as a string currently
	# so if data looks like: "[1, 2, 3]" json.data becomes type Array
	# and if data looks like: "{"first": 1, "second": 2, "third": 3}" then json.data becomes type Dictionary
	var json : JSON = JSON.new()
	var error : Error = json.parse(json_string)
	
	if error != Error.OK:
		Utils.trace_warning("JSON Parse Error: %s in %s at line %s" % [json.get_error_message(), json_string, json.get_error_line()])
		return {}
	
	# checking that our data is our chosen type
	if json.data is not Dictionary:
		Utils.trace_error("%s: JSON data received is not of type Dictionary") 
		return {}
	
	# pass data to SaveData
	return json.data as Dictionary
