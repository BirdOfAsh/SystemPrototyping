extends Control

@onready var load_scheduler: LoadScheduler = %LoadScheduler



func _ready() -> void:
	# stop game from immediately closing
	get_tree().auto_accept_quit = false
	load_scheduler.start_load_cycle()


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
		DataBroker.save_data_to_file(handler.get_data(), handler.file_name)
	
	await get_tree().process_frame
