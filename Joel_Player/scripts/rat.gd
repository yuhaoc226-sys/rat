extends CharacterBody2D

var speed = 300.0
var jump_velocity = -400.0
@onready var attack_cooldown_timer = $AttackTimer as Timer
@onready var attack_list = $AttackList

var second_jump = true
var paused = false
var attack_cooldown = true
var facing_left = false
var facing_right = true
var facing_up = false
var facing_down = false

var items = []

signal pickup(item)
signal attack
signal despawn_attack

func _ready() -> void:
	Global.playerRef = self
	items = Global.pullFromJSONDB()
	items[0].printOutItemPropterties()
	pass
func _physics_process(delta: float) -> void:
	if (!paused):
		# Add the gravity.
		speed = 300.0
		if not is_on_floor():
			velocity += get_gravity() * delta

		# Handle jump.
		if Input.is_action_just_pressed("ui_accept") and is_on_floor():
			velocity.y = jump_velocity
		
		if Input.is_action_just_pressed("ui_accept") and not is_on_floor():
			if (second_jump == true):
				velocity.y = jump_velocity
				second_jump = false
		
		if is_on_floor():
			second_jump = true
			
		if Input.is_action_pressed("sprint"):
			speed = 500.0
		
		if Input.is_action_pressed("face_left"):
			facing_left = true
			facing_right = false
			facing_up = false
			facing_down = false
		
		if Input.is_action_pressed("face_right"):
			facing_left = false
			facing_right = true
			facing_up = false
			facing_down = false
		
		if Input.is_action_pressed("face_up"):
			facing_left = false
			facing_right = false
			facing_up = true
			facing_down = false
		
		if Input.is_action_pressed("face_down"):
			facing_left = false
			facing_right = false
			facing_up = false
			facing_down = true
		
		if Input.is_action_just_pressed("attack") and (attack_cooldown):
			attack_cooldown = false
			attack.emit(global_position)
			attack_cooldown_timer.start()

		# Get the input direction and handle the movement/deceleration.
		# As good practice, you should replace UI actions with custom gameplay actions.
		var direction := Input.get_axis("ui_left", "ui_right")
		if direction:
			velocity.x = direction * speed
		else:
			velocity.x = move_toward(velocity.x, 0, speed)
		
		if direction > 0:
			$RatRight.visible = true
			$RatLeft.visible = false
		elif direction < 0:
			$RatRight.visible = false
			$RatLeft.visible = true

		move_and_slide()

func _on_testing_game_board_game_paused() -> void:
	paused = !paused

func _on_attack_timer_timeout() -> void:
	attack_cooldown = true
	attack_cooldown_timer.wait_time = 0.5
	despawn_attack.emit()
