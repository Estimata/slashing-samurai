extends Node2D
class_name Cutable

@onready var slash_piece_a := $SlashPieceA
@onready var slash_piece_b := $SlashPieceB

var shader_material_a: ShaderMaterial
var shader_material_b: ShaderMaterial

var is_cut := false
var vel_a := Vector2(-60, -120)
var vel_b := Vector2(60, -80)
var gravity := 980.0

func _ready() -> void:
	shader_material_a = slash_piece_a.material
	shader_material_b = slash_piece_b.material
	slash_piece_a.visible = false
	slash_piece_b.visible = false

func _process(delta: float) -> void:
	if not is_cut:
		return
	
	vel_a.y += gravity * delta
	vel_b.y += gravity * delta

	slash_piece_a.position += vel_a * delta
	slash_piece_b.position += vel_b * delta

func is_off_screen() -> bool:
	return slash_piece_a.global_position.y > get_viewport_rect().size.y + 200

func activate(sprite: AnimatedSprite2D, start_world: Vector2, end_world: Vector2) -> void:
	is_cut = true
	
	var uv_start := world_to_uv(sprite, start_world)
	var uv_end   := world_to_uv(sprite, end_world)

	var frame_tex = sprite.sprite_frames.get_frame_texture(
		sprite.animation, sprite.frame)
	slash_piece_a.texture = frame_tex
	slash_piece_b.texture = frame_tex
	slash_piece_a.flip_h = sprite.flip_h
	slash_piece_b.flip_h = sprite.flip_h
	slash_piece_a.visible = true
	slash_piece_b.visible = true

	_apply_cut(uv_start, uv_end)

func world_to_uv(sprite: AnimatedSprite2D, world_pos: Vector2) -> Vector2:
	var local_pos: Vector2 = sprite.to_local(world_pos)

	var frame_tex = sprite.sprite_frames.get_frame_texture(
		sprite.animation, sprite.frame)

	var atlas_size: Vector2
	var region: Rect2

	if frame_tex is AtlasTexture:
		atlas_size = frame_tex.atlas.get_size()
		region = frame_tex.region
	else:
		atlas_size = frame_tex.get_size()
		region = Rect2(Vector2.ZERO, atlas_size)

	var frame_uv := Vector2(
		(local_pos.x + region.size.x * 0.5) / region.size.x,
		(local_pos.y + region.size.y * 0.5) / region.size.y
	)
	if sprite.flip_h:
		frame_uv.x = 1.0 - frame_uv.x

	return Vector2(
		(region.position.x + frame_uv.x * region.size.x) / atlas_size.x,
		(region.position.y + frame_uv.y * region.size.y) / atlas_size.y
	)

func _apply_cut(uv_start: Vector2, uv_end: Vector2) -> void:
	shader_material_a.set_shader_parameter("cut_start",          uv_start)
	shader_material_a.set_shader_parameter("cut_end",            uv_end)
	shader_material_a.set_shader_parameter("keep_positive_side", true)
	shader_material_a.set_shader_parameter("feather",            0.002)

	shader_material_b.set_shader_parameter("cut_start",          uv_start)
	shader_material_b.set_shader_parameter("cut_end",            uv_end)
	shader_material_b.set_shader_parameter("keep_positive_side", false)
	shader_material_b.set_shader_parameter("feather",            0.002)
