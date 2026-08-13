extends Sprite2D

var velocity      : Vector2 = Vector2.ZERO
var fade_duration : float   = 0.6
var gravity       : float   = 400.0

var timer : float = 0.0


func setup(
	source        : AnimatedSprite2D,
	slash_start   : Vector2,   # world space
	slash_end     : Vector2,   # world space
	show_side     : float,     #  1.0 = potongan atas | -1.0 = potongan bawah
	vel           : Vector2,
	duration      : float = 0.6
) -> void:
	# ── Snapshot visual ──
	texture  = source.sprite_frames.get_frame_texture(source.animation, source.frame)
	flip_h   = source.flip_h
	flip_v   = source.flip_v
	centered = true

	global_position = source.global_position
	global_rotation = source.global_rotation
	global_scale    = source.global_scale

	velocity      = vel
	fade_duration = duration

	# ── Hitung cut_normal & cut_position dalam UV space ──
	#
	# 1. Arah slash & normal dalam world space
	var slash_dir    := (slash_end - slash_start).normalized()
	var normal_world := Vector2(-slash_dir.y, slash_dir.x)  # tegak lurus slash

	# 2. Konversi normal world → local space sprite (tanpa translasi)
	var normal_local := source.global_transform.affine_inverse().basis_xform(normal_world).normalized()

	# 3. Normal local → UV space
	#    UV space: sumbu Y terbalik dari local space Godot, scale = 1/tex_size
	var tex_size     := texture.get_size()
	var normal_uv    := (normal_local * Vector2(1.0, -1.0)).normalized()

	# 4. Titik tengah slash → UV space
	#    a. ke local space sprite
	var slash_mid_world := (slash_start + slash_end) * 0.5
	var mid_local       := source.to_local(slash_mid_world)
	#    b. local pixel → UV (0–1), origin di sudut kiri-atas texture
	var mid_uv          := (mid_local / tex_size) + Vector2(0.5, 0.5)

	# 5. cut_position = proyeksi mid_uv ke arah normal_uv
	#    Ini adalah titik perpotongan garis dengan sumbu normal di UV space
	var cut_pos := mid_uv.dot(normal_uv)

	# ── Setup shader ──
	material.set_shader_parameter("cut_normal",    normal_uv)
	material.set_shader_parameter("cut_position",  cut_pos)
	material.set_shader_parameter("show_side",     show_side)
	material.set_shader_parameter("edge_softness", 0.01)
	material.set_shader_parameter("alpha_mult",    1.0)


func _process(delta: float) -> void:
	timer += delta

	velocity.y      += gravity * delta
	global_position += velocity * delta
	global_rotation += deg_to_rad(90.0) * delta * sign(velocity.x + 0.001)

	material.set_shader_parameter("alpha_mult", 1.0 - (timer / fade_duration))

	if timer >= fade_duration:
		queue_free()
