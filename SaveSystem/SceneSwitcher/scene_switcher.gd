extends Control

@onready var load_scheduler: LoadScheduler = %LoadScheduler

var is_transitioning : bool = false


func _ready() -> void:
	DataBroker.current_path = get_tree().current_scene.name
	# stop game from immediately closing
	get_tree().auto_accept_quit = false
	load_scheduler.start_load_cycle()


func switch_scene_to_packed(scene : PackedScene, load_from_file : bool = true) -> void:
	if is_transitioning: return
	is_transitioning = true
	#get_tree().paused = true
	
	var error : Error = get_tree().change_scene_to_packed(scene)
	if error != OK:
		Utils.trace_error("Error while switching to scene: %s" % [scene])
		return
	
	DataBroker.current_path = get_tree().current_scene.name
	if load_from_file:
		load_scheduler.start_load_cycle()
		await load_scheduler.loading_complete
	
	is_transitioning = false
	#get_tree().paused = false


func save_game() -> void:
	var nodes : Array[Node] = get_tree().get_nodes_in_group(SaveHandler.GROUP)
	var save_handlers : Array[SaveHandler] = []
	for node in nodes:
		if node is not SaveHandler:
			continue
		save_handlers.append(node)
	
	
	for handler in save_handlers:
		DataBroker.save_data_to_file(handler.get_data(), handler.file_name)
	
	await get_tree().process_frame


func _notification(what: int) -> void:
	match what:
		Node.NOTIFICATION_WM_CLOSE_REQUEST, Node.NOTIFICATION_APPLICATION_PAUSED, Node.NOTIFICATION_EXIT_TREE:
			# save data before closing
			save_game()
			# close normally
			get_tree().quit()
