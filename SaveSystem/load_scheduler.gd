class_name LoadScheduler extends Node

## Connect to this signal to run code ALWAYS ONLY once all load stages are complete
signal loading_complete



func start_load_cycle() -> void:
	# ALWAYS wait until root is FULLY ready
	if !get_tree().root.is_node_ready():
		await get_tree().root.ready
	
	var buckets : Dictionary[int, Array] = get_load_stage_as_buckets()
	var stages : Array[int] = buckets.keys() as Array[int]
	stages.sort()
	
	for stage : int in stages:
		print()
		print('loading stage: %s' % stage)
		var handlers_to_load_this_stage : Array[SaveHandler] = get_typed_bucket(stage, buckets)
		var group_task_id : int = WorkerThreadPool.add_group_task(
			_do_handler_load_process.bind(handlers_to_load_this_stage),
			handlers_to_load_this_stage.size()
			)
		WorkerThreadPool.wait_for_group_task_completion(group_task_id)
		# just in case any call_deffered calls went out from the handlers
		await get_tree().process_frame
	
	loading_complete.emit()


func get_typed_bucket(stage : int, buckets : Dictionary[int, Array]) -> Array[SaveHandler]:
	var array : Array = buckets.get(stage, [])
	var typed_array : Array[SaveHandler] = []
	for val in array:
		if val is not SaveHandler:
			print('man what the fuck')
			return []
		typed_array.append(val)
	return typed_array


func get_load_stage_as_buckets() -> Dictionary[int, Array]:
	# One bucket per stage, as { load_stage : [handler, handler] }
	var buckets : Dictionary[int, Array] = {}
	for node in get_tree().get_nodes_in_group(SaveHandler.GROUP):
		var handler : SaveHandler = node as SaveHandler
		if handler == null:
			continue
		buckets.get_or_add(handler.load_stage, []).append(handler)
	return buckets


func _do_handler_load_process(idx : int, save_handlers : Array[SaveHandler]) -> void:
	var handler : SaveHandler = save_handlers.get(idx)
	handler.call_deferred_thread_group("load_data")
	#await handler.load_data.call_deferred()
