class_name TestSaveSystem extends Node3D


@onready var load_scheduler: LoadScheduler = %LoadScheduler
@onready var data_broker: DataBroker = %DataBroker


func _ready() -> void:
	load_scheduler.loading_complete.connect(_on_load_scheduler_loading_complete)
	


func _on_load_scheduler_loading_complete() -> void:
	print("yayyy the game can start now!")




func _input(event: InputEvent) -> void:
	# show cursor in first person mode
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		data_broker.save_game()
		#get_tree().quit()
	
	# capture cursor on mouse click
	if event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
