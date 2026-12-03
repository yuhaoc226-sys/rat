extends TileMapLayer

@export var elevatorGateLeverTriggered = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$ChTscn_SewerToPlattform12345.rotation_degrees = 0
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	


func _on_area_2d_body_entered(body: Node2D) -> void:
	if (!elevatorGateLeverTriggered):
		$elevator/elevatorGateLever/elevatorGateLever.flip_h = true
		$elevator/elevatorGate.open()
		print("collide")
	pass # Replace with function body.
