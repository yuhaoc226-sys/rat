extends Node2D

var attack_scene: PackedScene = load("res://Joel_Player/scenes/rat_attack.tscn")
var attack = attack_scene.instantiate()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	attack.collision_layer = 2;
	attack.collision_mask = 2;
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_rat_attack(pos) -> void:
	add_child(attack)
	attack.global_position = pos

func _on_rat_despawn_attack() -> void:
	remove_child(attack)
