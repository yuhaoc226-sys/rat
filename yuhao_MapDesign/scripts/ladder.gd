extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if  body is CharacterBody2D:
		body.climbing = true;
		
		
func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		body.climbing = false
		print("rat leave ladder")
		
