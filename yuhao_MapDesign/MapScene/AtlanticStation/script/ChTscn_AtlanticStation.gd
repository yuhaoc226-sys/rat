extends Node2D

var target_scene: PackedScene
var direction = Vector2.ZERO
var leaving = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$CanvasLayer/ColorRect.modulate.a = 1.0
	var fade_in = create_tween()
	fade_in.tween_property($CanvasLayer/ColorRect, "modulate:a", 0.0, 0.3)
	$CanvasLayer/ColorRect.modulate.a = 0.0
	if (rotation_degrees == 0):
		direction = Vector2(0,-1000)
	if (rotation_degrees == 90):
		direction = Vector2(-1000,0)
	if (rotation_degrees == 180):
		direction = Vector2(1000,0)
	if (rotation_degrees == 270):
		direction = Vector2(1000,0)
		
		


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	pass
	
func fade_to_black_for_one_second() -> void:
	var fade_rect = $CanvasLayer/ColorRect
	
	# Fade to black (0.2s), wait 1 second, then fade back in (0.2s)
	var tween = create_tween()
	tween.tween_property(fade_rect, "modulate:a", 1.0, 0.2)
	tween.tween_interval(1.0)
	tween.tween_property(fade_rect, "modulate:a", 0.0, 0.2)

func _on_player_leaving_the_scene(body: Node2D) -> void:
	if body is CharacterBody2D and not leaving:
		leaving = true
		body.velocity = direction
		
		# 1. Black screen for 1 second
		var tween = create_tween()
		tween.tween_property($CanvasLayer/ColorRect, "modulate:a", 1.0, 0.2)
		tween.tween_interval(1.0)
		await tween.finished
		
		if target_scene != null:
			get_tree().change_scene_to_packed(target_scene)
		else:
			push_warning("No target_scene assigned to " + name)


func _on_player_entering_the_scene(body: Node2D) -> void:
	fade_to_black_for_one_second()
	if body is CharacterBody2D and !leaving:
		body.velocity= Vector2(0,-1000) *-1
