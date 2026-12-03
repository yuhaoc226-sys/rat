extends TileMapLayer

@onready var atlanticPlatform = load("res://yuhao_MapDesign/MapScene/AtlanticStation/scene/AtlanticPlatform12345.tscn")

func _ready() -> void:
	$ChTscn_AtlanticStation.target_scene = atlanticPlatform

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
