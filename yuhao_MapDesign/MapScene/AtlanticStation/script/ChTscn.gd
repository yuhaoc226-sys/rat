extends Node2D

@export var target_scene: PackedScene
@export var tpPoint : Vector2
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
	if body is CharacterBody2D and not leaving:
		leaving = true
		body.velocity = get_exit_direction()
		
		# Fade to black and wait 1 second
		var tween = create_tween()
		tween.tween_property($CanvasLayer/ColorRect, "modulate:a", 1.0, 0.2)
		tween.tween_interval(1.0)
		await tween.finished
		
		# Switch to the new scene
		if target_scene != null:
			Global.pushToJSONDB(Global.playerRef.items) ##### need to test later
			get_tree().change_scene_to_packed(target_scene)
			target_scene.ratInitialPosition = tpPoint
		else:
			push_warning("No target_scene assigned to " + name)

func _on_player_entering_the_scene(body: Node2D) -> void:
	if body is CharacterBody2D and not leaving:
		body.velocity = Vector2(0, 1000)
		
