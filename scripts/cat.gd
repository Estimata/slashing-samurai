extends Area2D
class_name Cat

signal slashed

@export var hit_sfx: AudioStream

@onready var sprite := $AnimatedSprite2D

const STARTLED_DURATION := 0.5

var is_fleeting := false
var startled_timer := 0.0
var is_slashed := false

func _process(delta: float) -> void:
	if startled_timer > 0:
		startled_timer -= delta
		global_position.x += 10 * delta
		return
		
	if is_fleeting:
		global_position.x -= GameData.normal_speed * 3 * delta
		return
		
	global_position.x -= GameData.normal_speed * delta
	
func receive_slash(_start: Vector2, _end: Vector2):
	if is_slashed:
		return
	
	is_slashed = true	
	sprite.play("stretch")
	startled_timer = STARTLED_DURATION
	await sprite.animation_finished
	sprite.play("run")
	is_fleeting = true
	slashed.emit()
