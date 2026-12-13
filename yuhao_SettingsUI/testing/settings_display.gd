extends Node2D

@onready var pausingUI = preload("res://yuhao_SettingsUI/pause/uiPause.tscn")
signal gamePaused
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	_uiCall()
	pass
	
func _uiCall() -> void:
	if Input.is_action_just_pressed("openSettings"):
 # Close the pause menu.
		if has_node("uiPause"):
			get_node("uiPause").queue_free()
			get_tree().paused = false
			gamePaused.emit()
			return
		var pause_instance = pausingUI.instantiate()
		pause_instance.name = "uiPause"
		add_child(pause_instance)

		get_tree().paused = true
		gamePaused.emit()
