extends Node2D

const RAT_SCENE: PackedScene = preload("res://Joel_Player/scenes/rat.tscn")

@export var target_scene: PackedScene
@export var target_spawn_pos: Vector2 = Vector2.ZERO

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
		body.set_physics_process(false)
		body.velocity = Vector2.ZERO
		var exit_offset: Vector2 = get_exit_direction().normalized() * 150.0
		var move_tween = create_tween()
		move_tween.tween_property(body, "global_position", body.global_position + exit_offset, 0.4)
		
		var tween = create_tween()
		tween.tween_property($CanvasLayer/ColorRect, "modulate:a", 1.0, 0.2)
		tween.tween_interval(1.0)
		await tween.finished
		
		if target_scene != null:
			Global.pushToJSONDB(Global.playerRef.items)
			
			var next_scene_instance = target_scene.instantiate()
			var new_rat = RAT_SCENE.instantiate()
			
			new_rat.position = target_spawn_pos
			
			next_scene_instance.add_child(new_rat)
			next_scene_instance.rat = new_rat
			
			var current_scene = get_tree().current_scene
			get_tree().root.add_child(next_scene_instance)
			get_tree().current_scene = next_scene_instance
			current_scene.queue_free()
		else:
			push_warning("No target_scene assigned to " + name)

func _on_player_entering_the_scene(body: Node2D) -> void:
	if body is CharacterBody2D and not leaving:
		body.velocity = Vector2(0, 1000)
