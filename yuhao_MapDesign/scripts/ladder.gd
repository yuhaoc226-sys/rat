extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited) 

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and "climbing" in body:
		body.climbing = true
		print("rat entered ladder")

func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D and "climbing" in body:
		body.climbing = false
		print("rat leave ladder")
