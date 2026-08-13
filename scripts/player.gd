extends CharacterBody2D
class_name Player

@onready var joystick = %Joystick
@onready var sprite = $PlayerSprite 

@export var min_speed := 80.0
@export var max_speed := 400.0
@export var curve_power := 2.5
@export var deadzone := 0.1

@onready var initial_position = global_position

func _physics_process(_delta):
	if GameData.current_game_state != GameData.GameState.ROAM:
		return
		
	var dir = joystick.direction
	var strength = dir.length()
	
	# Deadzone
	if strength < deadzone:
		strength = 0.0
		dir = Vector2.ZERO
	
	# Non-linear speed
	var t = pow(strength, curve_power)
	var speed_now = lerp(min_speed, max_speed, t)
	
	# Movement
	if strength > 0:
		velocity = dir.normalized() * speed_now
	else:
		velocity = Vector2.ZERO
	
	move_and_slide()
	
	_update_animation(dir, strength)


func _update_animation(dir: Vector2, strength: float):
	if strength == 0:
		sprite.play("idle")
		sprite.speed_scale = 1.0
		return
	
	# Run animation
	sprite.play("run")
	
	# Anim speed ikut seberapa jauh joystick
	sprite.speed_scale = lerp(0.5, 1.8, pow(strength, 1.2))
	
	# Flip horizontal
	if dir.x != 0:
		sprite.flip_h = dir.x < 0

func reset_state():
	global_position = initial_position
	sprite.flip_h = false
