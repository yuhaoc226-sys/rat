extends CharacterBody2D

var speed = 300.0
var jump_velocity = -400.0

@onready var attack_cooldown_timer = $AttackTimer as Timer
@onready var attack_list = $AttackList

@onready var hp_row = $HPHUD/HPRow as HBoxContainer
@onready var moon_phase_label = $HPHUD/MoonPhaseLabel as Label
@onready var hp_hud = $HPHUD as CanvasLayer
@onready var testing_game_board = $Camera2D/TestingGameBoard

const BATTERY_TEXTURE = preload("res://assets/shared/ratEnergy.png")
const BATTERY_SIZE = Vector2(32, 32)
const BATTERY_SEPARATION = 4

var hp_icons: Array[TextureRect] = []

var second_jump = true
var paused = false
var attack_cooldown = true

var facing_left = false
var facing_right = true
var facing_up = false
var facing_down = false

var items = []

# Stores the TextureRect nodes representing individual batteries.
var battery_icons: Array[TextureRect] = []

signal pickup(item)
signal attack
signal despawn_attack


func _ready() -> void:
	Global.playerRef = self

	testing_game_board.gamePaused.connect(
		_on_testing_game_board_game_paused
	)

	items = Global.pullFromJSONDB()
	items[0].printOutItemPropterties()

	create_hp_hud()
	refresh_hp_hud()


func _physics_process(delta: float) -> void:
	if not paused:
		speed = 300.0

		if not is_on_floor():
			velocity += get_gravity() * delta

		if Input.is_action_just_pressed("ui_accept") and is_on_floor():
			velocity.y = jump_velocity

		if Input.is_action_just_pressed("ui_accept") and not is_on_floor():
			if second_jump:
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

		# Attacking consumes one energy.
		if Input.is_action_just_pressed("attack") and attack_cooldown:
			if consume_energy(1):
				attack_cooldown = false
				attack.emit(global_position)
				attack_cooldown_timer.start()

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

func create_hp_hud() -> void:
	for icon in hp_icons:
		icon.queue_free()

	hp_icons.clear()

	for i in range(Global.max_hp):
		var battery := TextureRect.new()

		battery.texture = BATTERY_TEXTURE
		battery.custom_minimum_size = BATTERY_SIZE
		battery.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		battery.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

		hp_row.add_child(battery)
		hp_icons.append(battery)

	var total_width = (
		Global.max_hp * BATTERY_SIZE.x
		+ max(0, Global.max_hp - 1) * BATTERY_SEPARATION
	)

	hp_row.add_theme_constant_override(
		"separation",
		BATTERY_SEPARATION
	)

	hp_row.custom_minimum_size = Vector2(
		total_width + 40,
		BATTERY_SIZE.y
	)


func refresh_hp_hud() -> void:
	Global.hp = clampi(Global.hp, 0, Global.max_hp)

	for i in range(hp_icons.size()):
		if i < Global.hp:
			hp_icons[i].modulate = Color.WHITE
		else:
			hp_icons[i].modulate = Color.BLACK

	var hp_percentage = float(Global.hp) / float(Global.max_hp)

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

	Global.hp = maxi(0, Global.hp - amount)
	refresh_hp_hud()


func restore_hp(amount: int) -> void:
	if amount <= 0:
		return

	Global.hp = mini(
		Global.hp + amount,
		Global.max_hp
	)

	refresh_hp_hud()


func increase_max_hp(amount: int) -> void:
	if amount <= 0:
		return

	Global.max_hp += amount
	Global.hp += amount

	create_hp_hud()
	refresh_hp_hud()
	
	
func refresh_energy_hud() -> void:
	var current_energy = clampi(
		Global.energy,
		0,
		Global.max_energy
	)

	Global.energy = current_energy
	
	for i in range(battery_icons.size()):
		if i < current_energy:
			battery_icons[i].modulate = Color.WHITE
		else:
			battery_icons[i].modulate = Color.BLACK

func consume_energy(amount: int) -> bool:
	if amount <= 0:
		return true

	if Global.energy < amount:
		return false

	Global.energy -= amount
	refresh_energy_hud()

	return true


func restore_energy(amount: int) -> void:
	if amount <= 0:
		return

	Global.energy = mini(
		Global.energy + amount,
		Global.max_energy
	)

	refresh_energy_hud()


func increase_max_energy(amount: int) -> void:
	if amount <= 0:
		return

	Global.max_energy += amount
	Global.energy += amount

	create_hp_hud()
	refresh_hp_hud()

func _on_testing_game_board_game_paused() -> void:
	paused = !paused
	print("Pause callback called. Paused: ", paused)
	if paused:
		hp_hud.visible = false
	else:
		hp_hud.visible = false


func _on_attack_timer_timeout() -> void:
	attack_cooldown = true
	attack_cooldown_timer.wait_time = 0.5
	despawn_attack.emit()
