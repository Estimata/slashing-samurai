extends Area2D
class_name Enemy

signal died

enum Types {
	SKELETON,
	BIRD
}

@export var type: Types
@export var hit_sfx: AudioStream
@export var sprite: AnimatedSprite2D
@export var cutable: Cutable
@export var hp := 100
@export var speed := 60
@export var score := 100

const KNOCKBACK_DURATION := 0.2

var knockback_timer := 0.0
var knockback_direction := Vector2.ZERO

func setup(
	p_position: Vector2 = Vector2(0.0, 0.0), 
	p_scale: float = 1.0, 
	p_hp: int = self.hp,
	p_speed: int = self.speed,
	p_score: int = self.score
) -> void:
	position = p_position
	scale = Vector2(p_scale, p_scale)
	hp = p_hp
	speed = p_speed
	score = p_score

func _process(delta: float) -> void:
	if not cutable.is_cut:
		if knockback_timer > 0:
			knockback_timer -= delta
			global_position.x -= GameData.normal_speed * delta
			global_position += knockback_direction * 80 * delta
		else:
			global_position.x -= (GameData.normal_speed + speed) * delta
		return

	if cutable.is_off_screen():
		queue_free()

func receive_slash(start_world: Vector2, end_world: Vector2) -> void:
	hp -= GameData.player_dmg
	if hp > 0:
		knockback_direction = (end_world - start_world).normalized()
		_apply_knockback()
		return

	if cutable.is_cut:
		return

	sprite.visible = false
	sprite.stop()

	cutable.activate(sprite, start_world, end_world)
	VisualManager.create_floating_text(str(score), global_position)
	
	GameData.add_score(score)
	died.emit()
	
func _apply_knockback() -> void:
	knockback_timer = KNOCKBACK_DURATION
	var tween := create_tween()
	tween.tween_property(sprite, "self_modulate", Color(4, 4, 4, 1), 0.05)
	tween.tween_property(sprite, "self_modulate", Color.WHITE, 0.1)
