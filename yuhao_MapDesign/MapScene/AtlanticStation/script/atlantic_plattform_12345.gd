extends TileMapLayer


# Called when the node enters the scene tree for the first time.
# AtlanticPlattform script (Second script)
@onready var rat: CharacterBody2D = $Rat
var ratRespawnPos: Vector2

func _ready() -> void:
	ratRespawnPos = rat.global_position

	$DeathReturn.body_shape_entered.connect(
		_on_death_return_body_shape_entered
	)

	var chtscnSewer = $ChTscnArea/ChTscnSewer
	chtscnSewer.rotation_degrees = 0
	chtscnSewer.target_scene = load(
		"res://yuhao_MapDesign/MapScene/AtlanticStation/scene/AtlanticSewer.tscn"
	)
	chtscnSewer.target_spawn_pos = Vector2(2037, 181)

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

@export var elevatorGateLeverTriggered = false
func _on_elevator_area_entered(area: Area2D) -> void:
	if not elevatorGateLeverTriggered:
		elevatorGateLeverTriggered = true
		$elevator/elevatorGateLever/elevatorGateLever.flip_h = true
		$elevator/elevatorGate.open()
		print("Attack hit lever!")
		

		
		
func respawn_rat() -> void:
	rat.global_position = ratRespawnPos
	rat.velocity = Vector2.ZERO

	rat.visible = true
	rat.set_physics_process(true)

	rat_respawning = false



	
var rat_respawning := false

func _on_kill_zone_body_entered(body: Node2D) -> void:
	if body != rat or rat_respawning:
		return
	rat_respawning = true

	rat.take_damage(1)
	Global.pushToJSONDB(Global.playerRef.items)

	rat.velocity = Vector2.ZERO
	rat.set_physics_process(false)
	rat.visible = false

	await get_tree().create_timer(0.5).timeout

	respawn_rat()

func _on_death_return_body_shape_entered(
	body_rid: RID,
	body: Node2D,
	body_shape_index: int,
	local_shape_index: int
) -> void:
	if body != rat:
		return

	var owner_id: int = $DeathReturn.shape_find_owner(local_shape_index)

	if owner_id == -1:
		return

	var checkpoint = $DeathReturn.shape_owner_get_owner(owner_id)

	if checkpoint is CollisionShape2D:
		ratRespawnPos = checkpoint.global_position

		print("Checkpoint activated: ", checkpoint.name)
		print("Respawn position: ", ratRespawnPos)

@export var SnailGateLeverTriggered = false
func _on_snail_boss_gate_area_entered(area: Area2D) -> void:
	if not SnailGateLeverTriggered:
		SnailGateLeverTriggered = true
		$SnailBossGate/SnailGateLever/SnailGateLever.flip_h = true
		$SnailBossGate/SnailBossGate.open()
		print("Attack hit lever!")
