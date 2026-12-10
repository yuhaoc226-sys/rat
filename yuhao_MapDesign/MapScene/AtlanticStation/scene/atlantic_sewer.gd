# AtlanticSewer script (First script)
extends TileMapLayer

func _ready() -> void:
	var ChTscn_Atlantic12345 = $Area2D/ChTscn_AtlanticStation
	ChTscn_Atlantic12345.rotation_degrees = 0
	ChTscn_Atlantic12345.target_scene = load("res://yuhao_MapDesign/MapScene/AtlanticStation/scene/AtlanticPlattform12345.tscn")
	
	# Tell the next scene to hop 80 right and 120px up 
	ChTscn_Atlantic12345.landing_offset = Vector2(80, -120)
	ChTscn_Atlantic12345.jump_height = 40.0
