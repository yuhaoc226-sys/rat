extends TileMapLayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var ChTscn_Atlantic12345 = $Area2D/ChTscn_AtlanticStation
	ChTscn_Atlantic12345.rotation_degrees = 0
	ChTscn_Atlantic12345.target_scene = load("res://yuhao_MapDesign/MapScene/AtlanticStation/scene/AtlanticSewer.tscn")
	ChTscn_Atlantic12345.tpPoint = Vector2(122,-447)
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
