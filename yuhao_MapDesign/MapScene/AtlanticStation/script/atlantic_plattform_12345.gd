extends TileMapLayer

@onready var atlanticSewer = preload("res://yuhao_MapDesign/MapScene/AtlanticStation/scene/AtlanticSewer.tscn")
@export var elevatorGateLeverTriggered = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$ChTscn_SewerToPlattform12345.rotation_degrees = 0
	$ChTscn_SewerToPlattform12345.target_scene = atlanticSewer

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_elevator_area_entered(area: Area2D) -> void:
	print("collide")
	if (!$elevator/elevatorGate._is_open):
		$elevator/elevatorGateLever/elevatorGateLever.flip_h = true
		$elevator/elevatorGate.open()
