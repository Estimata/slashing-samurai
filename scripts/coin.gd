extends Area2D
class_name Coin

@export var cutable: Cutable
@export var hit_sfx: AudioStream

@onready var sprite := $AnimatedSprite2D
@onready var ui := $UI

func _process(delta: float) -> void:
	global_position.x -= GameData.normal_speed * delta
	
	if cutable.is_off_screen():
		queue_free()

func setup(offset: Vector2):
	position = offset

func receive_slash(start_world: Vector2, end_world: Vector2) -> void:
	if cutable.is_cut:
		return

	sprite.visible = false
	sprite.stop()

	cutable.activate(sprite, start_world, end_world)
	VisualManager.create_floating_text("50", global_position)
	
	GameData.add_score(50)
