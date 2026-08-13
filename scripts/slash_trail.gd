extends Area2D

signal cat_slashed
signal enemy_slashed

@export var default_hit_sfx: AudioStream

@onready var collision := $CollisionShape2D
@onready var sprite := $Sprite2D

var start_point: Vector2
var end_point: Vector2

var is_slashed := false

func _process(delta: float) -> void:
	global_position.x -= GameData.normal_speed * delta
	
func create_trail(p_start: Vector2, p_end: Vector2) -> void:
	start_point = p_start
	end_point = p_end
	
	var dir := end_point - start_point
	var length := dir.length()
	
	global_position = start_point
	rotation = dir.angle()
	
	collision.shape.size = Vector2(length, collision.shape.size.y)
	collision.position   = Vector2(length * 0.5, 0.0)
	
	sprite.scale.x  = length / sprite.texture.get_width()
	sprite.position = Vector2(length * 0.5, 0.0)
	
	_animate_and_erase()
	
func _animate_and_erase() -> void:
	var mat := sprite.material as ShaderMaterial
	if mat:
		mat.set_shader_parameter("progress", 0.0)
		
		var tween := create_tween()
		tween.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		tween.tween_method(
			func(v: float) -> void: mat.set_shader_parameter("progress", v),
			0.0, 1.0, 0.3
		)
		await tween.finished
		
	queue_free()
	
func _on_area_entered(area: Area2D) -> void:
	if area.has_method("receive_slash"):
		area.receive_slash(start_point, end_point)
		if area is Cat:
			cat_slashed.emit()
			
		if is_slashed:
			return
		
		is_slashed = true
		
		if area is Enemy:
			enemy_slashed.emit()
		
		var hit_sfx = area.hit_sfx
		if hit_sfx:
			AudioManager.play_sfx(area.hit_sfx)
		else:
			AudioManager.play_sfx(default_hit_sfx)
