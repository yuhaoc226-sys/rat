extends TileMapLayer

@export var elevatorGateLeverTriggered = false
@export var ratInitialPosition = Vector2(0,0)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var chtscnSewer = $ChTscnArea/ChTscnSewer
	$Rat.position = ratInitialPosition
	
	chtscnSewer.rotation_degrees = 0
	chtscnSewer.target_scene = load("res://yuhao_MapDesign/MapScene/AtlanticStation/scene/AtlanticSewer.tscn")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	


func _on_area_2d_body_entered(body: Node2D) -> void:
	if (!elevatorGateLeverTriggered):
		$elevator/elevatorGateLever/elevatorGateLever.flip_h = true
		$elevator/elevatorGate.open()
		print("collide")
	pass # Replace with function body.


func _on_ch_tscn_area_entered(area: Area2D) -> void:
	if (area == $elevator/ChTscnArea/ChTscn_toSewer):
		$elevator/ChTscnArea/ChTscn_toSewer.target_scene = "res://yuhao_MapDesign/MapScene/AtlanticStation/scene/AtlanticSewer.tscn"
