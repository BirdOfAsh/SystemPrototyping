class_name LoadScheduler extends Node

## Connect to this signal to run code ALWAYS ONLY once all load stages are complete
signal loading_complete

func start_load_cycle() -> void:
	var nodes_from_tree : Array[Node] = get_tree().get_nodes_in_group(SaveHandler.GROUP)
	var save_handlers : Array[SaveHandler] = []
	for node in nodes_from_tree:
		if node is not SaveHandler:
			continue
		save_handlers.append(node)
	
	for curr_load_stage in range(save_handlers.size()):
		for handler_index in save_handlers.size():
			var handler : SaveHandler = save_handlers.get(handler_index) as SaveHandler
			if handler == null:
				continue
			if handler.load_stage == curr_load_stage:
				handler.load_data(DataBroker.from_file())
				save_handlers.remove_at(handler_index)
			
		if save_handlers.size() == 0:
			loading_complete.emit()
			return
	
	Utils.trace_error("Unable to load: %s" % save_handlers)



func get_load_stage_buckets() -> Dictionary[int, Array]:
	# One bucket per stage, as { load_stage : [handler, handler] }
	var buckets : Dictionary[int, Array] = {}
	for node in get_tree().get_nodes_in_group(SaveHandler.GROUP):
		var handler := node as SaveHandler
		if handler != null:
			buckets.get_or_add(handler.load_stage, []).append(handler)
	return buckets
