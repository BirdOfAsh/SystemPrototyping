class_name Utils extends Node


static func remap_with_clamp(val : float, start_min : float, start_max : float, target_min : float, target_max : float) -> float:
	return clampf(remap(val, start_min, start_max, target_min, target_max), target_min, target_max)


static func nearly_equal(a: float, b: float, epsilon: float = 1e-9) -> bool:
	return absf(a - b) < epsilon


static func disconnect_safely(signal_ref : Signal, callable : Callable) -> void:
	if signal_ref.is_connected(callable):
		signal_ref.disconnect(callable)
	else:
		push_warning("Signal %s tried to disconnect from %s but there was no connection" % [signal_ref.get_name(), callable])
		push_warning(Engine.capture_script_backtraces(true))


static func connect_safely(signal_ref : Signal, callable : Callable) -> void:
	if !signal_ref.is_connected(callable):
		signal_ref.connect(callable)
	else:
		push_warning("Signal %s tried to connect to %s but there was already a connection" % [signal_ref.get_name(), callable])
		push_warning(Engine.capture_script_backtraces(true))


static func trace_error(error : String) -> void:
	printerr(error)
	printerr(Engine.capture_script_backtraces(true))


static func trace_warning(error : String) -> void:
	push_warning(error)
	push_warning(Engine.capture_script_backtraces(true))


static func filter_empty_string_values(value : Variant) -> bool:
	if value == null:
		return false
	if value == "":
		return false
	return true


static func string_array_content_is_equivalent(arr1_orig : Array[String], arr2_orig : Array[String]) -> bool:
	var arr1 : Array[String] = arr1_orig.filter(filter_empty_string_values) as Array[String]
	var arr2 : Array[String] = arr2_orig.filter(filter_empty_string_values) as Array[String]
	
	if JSON.stringify(arr1).hash() == JSON.stringify(arr2).hash():
		return true
	return false
