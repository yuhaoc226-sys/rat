extends TileMapLayer

@export var elevatorGateLeverTriggered = false
# Called when the node enters the scene tree for the first time.
# AtlanticPlattform script (Second script)
@onready var ratRespawnPos;
@onready var rat : CharacterBody2D

func _ready() -> void:
	var chtscnSewer = $ChTscnArea/ChTscnSewer
	chtscnSewer.rotation_degrees = 0
	chtscnSewer.target_scene = load("res://yuhao_MapDesign/MapScene/AtlanticStation/scene/AtlanticSewer.tscn")
	
	if get_tree().root.has_meta("spawn_jump_data"):
		var jump_data = get_tree().root.get_meta("spawn_jump_data")
		get_tree().root.remove_meta("spawn_jump_data")
		play_spawn_jump(jump_data["offset"], jump_data["height"])

func play_spawn_jump(offset: Vector2, extra_height: float) -> void:
	var rat = $Rat

	rat.set_physics_process(false)
	rat.set_meta("is_spawn_jumping", true)

	var start_pos = rat.position
	var land_pos = start_pos + offset
	var peak_pos = Vector2(
		lerp(start_pos.x, land_pos.x, 0.5),
		min(start_pos.y, land_pos.y) - extra_height
	)
	
	var tween = create_tween()
	tween.tween_property(rat, "position", peak_pos, 0.35)\
		.set_trans(Tween.TRANS_QUAD)\
		.set_ease(Tween.EASE_OUT)
	tween.tween_property(rat, "position", land_pos, 0.25)\
		.set_trans(Tween.TRANS_QUAD)\
		.set_ease(Tween.EASE_IN)
		
	await tween.finished
	
	rat.velocity = Vector2.ZERO
	rat.set_meta("is_spawn_jumping", false)
	rat.set_physics_process(true)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _on_ch_tscn_area_entered(area: Area2D) -> void:
	if (area == $elevator/ChTscnArea/ChTscn_toSewer):
		$elevator/ChTscnArea/ChTscn_toSewer.target_scene = load("res://yuhao_MapDesign/MapScene/AtlanticStation/scene/AtlanticSewer.tscn")


func _on_elevator_area_entered(area: Area2D) -> void:
	if not elevatorGateLeverTriggered:
		elevatorGateLeverTriggered = true
		$elevator/elevatorGateLever/elevatorGateLever.flip_h = true
		$elevator/elevatorGate.open()
		print("Attack hit lever!")
		
		
func respawn_rat() -> void:
	rat.velocity = Vector2.ZERO
	rat.global_position = ratRespawnPos

func _on_death_return_area_entered(area: Area2D) -> void:
	ratRespawnPos = area.global_position
	print("Set spawn at ", area.name, " -> ", ratRespawnPos)


func _on_kill_zone_area_entered(area: Area2D) -> void:
	if (area == rat):
		Global.pushToJSONDB(Global.playerRef.items)
		rat.take_damage(1)
		rat.queue_free()
		pass
