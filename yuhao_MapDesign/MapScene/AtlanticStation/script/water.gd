extends Node2D

@export var entered_water = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
		
	pass


func _on_static_body_2d_body_entered(body: Node2D) -> void:
	body.velocity += Vector2(0,1)
