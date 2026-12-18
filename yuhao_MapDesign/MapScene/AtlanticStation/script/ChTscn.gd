extends Node2D

@export var target_scene: PackedScene
@export var target_spawn_pos: Vector2 = Vector2.ZERO

var leaving: bool = false


func _ready() -> void:
	$CanvasLayer/ColorRect.modulate.a = 1.0

	var fade_in = create_tween()
	fade_in.tween_property(
		$CanvasLayer/ColorRect,
		"modulate:a",
		0.0,
		0.3
	)


func get_exit_direction() -> Vector2:
	match int(round(rotation_degrees)):
		0: return Vector2(0, -1000)
		90: return Vector2(-1000, 0)
		180: return Vector2(0, 1000)
		270: return Vector2(1000, 0)

	return Vector2.ZERO


func _on_player_leaving_the_scene(body: Node2D) -> void:
	if not body is CharacterBody2D or leaving:
		return

	leaving = true

	# Keep a reference to the existing rat.
	var rat: CharacterBody2D = body

	# Stop player movement.
	rat.velocity = Vector2.ZERO
	rat.set_physics_process(false)

	# Animate the rat entering the transition.
	var exit_offset = get_exit_direction().normalized() * 150.0

	var move_tween = create_tween()
	move_tween.tween_property(
		rat,
		"global_position",
		rat.global_position + exit_offset,
		0.4
	)

	# Fade to black.
	var fade_tween = create_tween()
	fade_tween.tween_property(
		$CanvasLayer/ColorRect,
		"modulate:a",
		1.0,
		0.2
	)
	fade_tween.tween_interval(1.0)

	await fade_tween.finished

	if target_scene == null:
		push_warning("No target_scene assigned to " + name)
		rat.set_physics_process(true)
		leaving = false
		return
	Global.pushToJSONDB(Global.playerRef.items)
	var next_scene_instance = target_scene.instantiate()
	var destination_rat = next_scene_instance.get_node_or_null("Rat")
	if destination_rat != null:
		destination_rat.free()


	var current_scene = get_tree().current_scene
	rat.get_parent().remove_child(rat)

	next_scene_instance.add_child(rat)

	# Set destination
	rat.global_position = next_scene_instance.to_global(target_spawn_pos)
	rat.velocity = Vector2.ZERO

	# Add the destination map 
	get_tree().root.add_child(next_scene_instance)
	get_tree().current_scene = next_scene_instance
	
	rat.set_physics_process(true)

	current_scene.queue_free()


func _on_player_entering_the_scene(body: Node2D) -> void:
	if body is CharacterBody2D and not leaving:
		body.velocity = Vector2(0, 1000)
