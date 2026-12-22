extends CharacterBody2D
#test

var speed = 300.0
var jump_velocity = -400.0
var climbing = false;

var attack_scene: PackedScene = load("res://Joel_Player/scenes/rat_attack.tscn")
var attack = attack_scene.instantiate()

@onready var attack_duration_timer = $AttackDuration as Timer
@onready var attack_cooldown_timer = $AttackCooldown as Timer
@onready var dash_timer = $DashTimer as Timer
@onready var attack_list = $AttackList

@onready var hp_row = $HPHUD/HPRow as HBoxContainer
@onready var moon_phase_label = $HPHUD/MoonPhaseLabel as Label
@onready var hp_hud = $HPHUD as CanvasLayer
@onready var testing_game_board = $Camera2D/TestingGameBoard

const BATTERY_TEXTURE = preload("res://assets/shared/ratEnergy.png")
const BATTERY_SIZE = Vector2(32, 32)
const BATTERY_SEPARATION = 4

var hp_icons: Array[TextureRect] = []

var paused = false

var second_jump = true

var attack_cooldown = true

enum State { DASH, RUN, WALK }
var current_State: State = State.WALK

var dash_num = 1

var rat_direction = 1
var previous_direction = 1

var items = []
var max_hp: int
var hp: int
var energy: int
var max_energy: int
var battery_icons: Array[TextureRect] = []

signal pickup(item)

func _ready() -> void:
	Global.playerRef = self
	testing_game_board.gamePaused.connect(
		_on_testing_game_board_game_paused
	)

	var dbCall = Global.pullFromJSONDB()
	items = dbCall[0]
	max_hp = dbCall[1][0]
	hp = dbCall[1][1]
	energy = 10
	max_energy = 10
	energy = dbCall[1][2]
	max_energy = dbCall[1][3]
	items[0].printOutItemPropterties()
	consume_energy(1)

	create_hp_hud()
	refresh_hud()
	
	attack.collision_layer = 2;
	attack.collision_mask = 2;
	
func _physics_process(delta: float) -> void:
	if not paused:
<<<<<<< HEAD
		if not is_on_floor():
			velocity += get_gravity() * delta
			
		if climbing:
			velocity -= get_gravity() * delta
			
=======
		speed = 300.0

		if not is_on_floor() and not climbing:
			velocity += get_gravity() * delta
			
>>>>>>> 71d795f8d50b56ca601de6841b275401b9eda88b
		if Input.is_action_just_pressed("ui_accept") and is_on_floor():
			velocity.y = jump_velocity

		if Input.is_action_just_pressed("ui_accept") and not is_on_floor():
			if second_jump:
				velocity.y = jump_velocity
				second_jump = false

		if is_on_floor():
			second_jump = true
			dash_num = 1
		
		if Input.is_action_pressed("sprint"):
			current_State = State.RUN
		elif (current_State != State.DASH):
			current_State = State.WALK
		
		if Input.is_action_just_pressed("dash"):
			current_State = State.DASH
		
		if Input.is_action_just_pressed("face_left"):
			rat_direction = 0

		if Input.is_action_just_pressed("face_right"):
			rat_direction = 1

		if Input.is_action_just_pressed("face_up"):
			rat_direction = 2

		if Input.is_action_just_pressed("face_down"):
			rat_direction = 3
		
		if Input.is_action_just_pressed("attack") and attack_cooldown:
			var pos_x = $".".global_position.x
			var pos_y = $".".global_position.y
			attack_cooldown = false
			attack_duration_timer.start()
			if (rat_direction == 0):
				attack.rat_position_x = pos_x - 200.0
				attack.rat_position_y = pos_y - 50.0
			if (rat_direction == 1):
				attack.rat_position_x = pos_x + 50.0
				attack.rat_position_y = pos_y - 50.0
			if (rat_direction == 2):
				attack.rat_position_x = pos_x - 75.0
				attack.rat_position_y = pos_y - 125.0
			if (rat_direction == 3):
				attack.rat_position_x = pos_x - 75.0
				attack.rat_position_y = pos_y + 25.0
			if (previous_direction == 1):
				rat_direction = 1
			elif (previous_direction == 0):
				rat_direction = 0
			attack_list.add_child(attack)
			
		var direction := Input.get_axis("ui_left", "ui_right")
		
		if direction > 0:
			$RatRight.visible = true
			$RatLeft.visible = false
			previous_direction = 1
		elif direction < 0:
			$RatRight.visible = false
			$RatLeft.visible = true
			previous_direction = 0

		move_and_slide()
		
		if current_State == State.WALK:
			speed = 300.0
			if direction:
				velocity.x = direction * speed
			else:
				velocity.x = move_toward(velocity.x, 0, speed)

		if current_State == State.RUN:
			speed = 500.0
			if direction:
				velocity.x = direction * speed
			else:
				velocity.x = move_toward(velocity.x, 0, speed)
		
		if current_State == State.DASH:
			if (dash_num > 0):
				dash_num -= 1
				speed = 750.0
				dash_timer.start()
				if direction:
					velocity.x = direction * speed
				else:
					velocity.x = move_toward(velocity.x, 0, speed)
				

func _on_attack_duration_timeout() -> void:
	attack_cooldown_timer.start()
	attack_list.remove_child(attack)

func _on_attack_cooldown_timeout() -> void:
	attack_cooldown = true

func _on_dash_timer_timeout() -> void:
	dash_num = 1
	is_dashing = false

func create_hp_hud() -> void:
	for icon in hp_icons:
		icon.queue_free()

	hp_icons.clear()

	for i in range(max_energy):
		var battery := TextureRect.new()

		battery.texture = BATTERY_TEXTURE
		battery.custom_minimum_size = BATTERY_SIZE
		battery.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		battery.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

		hp_row.add_child(battery)
		hp_icons.append(battery)

	var total_width = (
		max_energy * BATTERY_SIZE.x
		+ max(0, max_energy - 1) * BATTERY_SEPARATION
	)

	hp_row.add_theme_constant_override(
		"separation",
		BATTERY_SEPARATION
	)

	hp_row.custom_minimum_size = Vector2(
		total_width + 40,
		BATTERY_SIZE.y
	)


func refresh_hud() -> void:
	hp = clampi(hp, 0, max_hp)

	var current_energy = clampi(
			energy,
			0,
			max_energy
		)
	for i in range(hp_icons.size()):
		if i < current_energy:
			hp_icons[i].modulate = Color.WHITE
		else:
			hp_icons[i].modulate = Color.BLACK

	var hp_percentage = float(hp) / float(max_hp)

	if hp_percentage <= 0.0:
		moon_phase_label.text = "🌑"
	elif hp_percentage <= 0.25:
		moon_phase_label.text = "🌒"
	elif hp_percentage <= 0.50:
		moon_phase_label.text = "🌓"
	elif hp_percentage <= 0.75:
		moon_phase_label.text = "🌔"
	else:
		moon_phase_label.text = "🌕"


func take_damage(amount: int) -> void:
	if amount <= 0:
		return

	hp = maxi(0, hp - amount)
	refresh_hud()
	

func restore_hp(amount: int) -> void:
	if amount <= 0:
		return

	hp = mini(
		hp + amount,
		max_hp
	)

	refresh_hud()


func increase_max_hp(amount: int) -> void:
	if amount <= 0:
		return

	max_hp += amount
	hp += amount

	create_hp_hud()
	refresh_hud()
	
	
func refresh_energy_hud() -> void:
	var current_energy = clampi(
		energy,
		0,
		max_energy
	)

	energy = current_energy
	
	for i in range(battery_icons.size()):
		if i < current_energy:
			battery_icons[i].modulate = Color.WHITE
		else:
			battery_icons[i].modulate = Color.BLACK

func consume_energy(amount: int) -> bool:
	if amount <= 0:
		return true

	if energy < amount:
		return false

	energy -= amount
	refresh_energy_hud()

	return true


func restore_energy(amount: int) -> void:
	if amount <= 0:
		return

	energy = mini(
		energy + amount,
		max_energy
	)

	refresh_energy_hud()

func increase_max_energy(amount: int) -> void:
	if amount <= 0:
		return

	max_energy += amount
	energy += amount

	create_hp_hud()
	refresh_hud()

func _on_testing_game_board_game_paused() -> void:
	paused = !paused
	print("Pause callback called. Paused: ", paused)
	if paused:
		hp_hud.visible = false
	else:
		hp_hud.visible = true
