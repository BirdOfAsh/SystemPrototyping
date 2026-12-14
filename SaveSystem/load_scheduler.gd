class_name LoadScheduler extends Node

## Connect to this signal to run code ALWAYS ONLY once all load stages are complete
signal loading_complete

func start_load_cycle() -> void:
	var buckets : Dictionary[int, Array] = get_load_stage_as_buckets()
	var stages : Array[int] = buckets.keys() as Array[int]
	stages.sort()
	
	for stage : int in stages:
		var bucket : Array[SaveHandler] = buckets.get(stage, []) as Array[SaveHandler]
		#region singlethread method
		#for handler in bucket:
		#	await handler.load_data()
		#endregion
		#region multithreaded method
		var group_task_id : int = WorkerThreadPool.add_group_task(_do_handler_load_process.bind(bucket), bucket.size())
		WorkerThreadPool.wait_for_group_task_completion(group_task_id)
		# just in case
		await get_tree().process_frame
		#endregion

	loading_complete.emit()


func get_load_stage_as_buckets() -> Dictionary[int, Array]:
	# One bucket per stage, as { load_stage : [handler, handler] }
	var buckets : Dictionary[int, Array] = {}
	for node in get_tree().get_nodes_in_group(SaveHandler.GROUP):
		var handler : SaveHandler = node as SaveHandler
		if handler == null:
			continue
		buckets.get_or_add(handler.load_stage, []).append(handler)
	return buckets


## lambda for multithreading, bind the array for save handlers onto it!
func _do_handler_load_process(idx : int, save_handlers : Array[SaveHandler]) -> void:
	var handler : SaveHandler = save_handlers.get(idx)
	await handler.load_data()
