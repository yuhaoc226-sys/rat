extends Area2D

var rat_position_x
var rat_position_y
var new_position

# Called when the node enters the scene tree for the first time.
func _enter_tree() -> void:
	new_position = Vector2(rat_position_x,rat_position_y)
	global_position = new_position

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
