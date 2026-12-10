extends Node2D

@export var target_scene: PackedScene
@export var tpPoint: Vector2
@export var landing_offset: Vector2 = Vector2.ZERO # Set to non-zero (e.g., Vector2(80, -100)) for jump-out exits
@export var jump_height: float = 40.0               # Extra height above the landing spot

var leaving: bool = false

func _ready() -> void:
	$CanvasLayer/ColorRect.modulate.a = 1.0
	var fade_in = create_tween()
	fade_in.tween_property($CanvasLayer/ColorRect, "modulate:a", 0.0, 0.3)

func get_exit_direction() -> Vector2:
	match int(round(rotation_degrees)):
		0: return Vector2(0, -1000)   # Up
		90: return Vector2(-1000, 0)  # Left
		180: return Vector2(0, 1000)  # Down
		270: return Vector2(1000, 0)  # Right
	return Vector2.ZERO

func _on_player_leaving_the_scene(body: Node2D) -> void:
	if body is CharacterBody2D and not leaving and not body.get_meta("is_spawn_jumping", false):
		leaving = true
		body.velocity = get_exit_direction()
		
		var tween = create_tween()
		tween.tween_property($CanvasLayer/ColorRect, "modulate:a", 1.0, 0.2)
		tween.tween_interval(1.0)
		await tween.finished
		
		if target_scene != null:
			# Pass the landing data directly to the next scene via root metadata
			if landing_offset != Vector2.ZERO:
				get_tree().root.set_meta("spawn_jump_data", {
					"offset": landing_offset,
					"height": jump_height
				})
				
			Global.pushToJSONDB(Global.playerRef.items)
			get_tree().change_scene_to_packed(target_scene)
		else:
			push_warning("No target_scene assigned to " + name)

func _on_player_entering_the_scene(body: Node2D) -> void:
	# Do not push the player down if they are currently executing a spawn jump
	if body is CharacterBody2D and not leaving and not body.get_meta("is_spawn_jumping", false):
		body.velocity = Vector2(0, 1000)
