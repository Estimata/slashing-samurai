extends Control
class_name VFX

@export var root: Node2D

@onready var white_flash := %WhiteFlash
@onready var game_over_label := %GameOverLabel 
@onready var flash_rect := %FlashRect
@onready var red_flash := %RedFlash

var shake_tween: Tween
var shake_origin: Vector2 = Vector2(0.0, 0.0)
var last_strike := 0

const STRIKE_INTENSITY = [
	0.0,
	0.50,
	0.70,
	0.90
]

func _ready() -> void:
	root.enemy_striked.connect(_update_danger_vignette)
	
func play_strike_effect(enemy_strike: int):
	Input.vibrate_handheld(80)
	_flash_screen()

	var s = clamp(enemy_strike, 1, 3)

	var strength = 6.0 + s * 2.0
	var duration = 0.25 + s * 0.05
	var steps = 6 + s * 2

	_shake_node(strength, duration, steps)

func play_hit_effect(duration: float = 0.08, time_scale: float = 0.45) -> void:
	if Engine.time_scale < 1.0:
		return
		
	var original_scale := Engine.time_scale
	
	Input.vibrate_handheld(40)
	
	Engine.time_scale = time_scale
	
	await get_tree().create_timer(duration).timeout
	
	Engine.time_scale = original_scale
	_shake_node()

func play_doom_effect():
	Input.vibrate_handheld(240)
	_flash_screen()
	
func _flash_screen():
	var tween = create_tween()
	red_flash.color = Color(1, 0, 0, 0.45)
	tween.tween_property(red_flash, "color:a", 0.0, 0.35)\
		.set_ease(Tween.EASE_OUT)

func _update_danger_vignette(strike:int):
	if strike == last_strike:
		return
		
	var mat : ShaderMaterial = flash_rect.material
	var target = STRIKE_INTENSITY[clamp(strike,0,STRIKE_INTENSITY.size()-1)]

	var tween = create_tween()

	if strike > last_strike:
		tween.tween_property(
			mat,
			"shader_parameter/intensity",
			target,
			0.35
		).set_ease(Tween.EASE_OUT)

		_heartbeat_pulse()
		_shake_node()

	elif strike < last_strike:
		tween.tween_property(
			mat,
			"shader_parameter/intensity",
			target,
			0.6
		).set_ease(Tween.EASE_OUT)

	last_strike = strike

func _heartbeat_pulse():
	var mat : ShaderMaterial = flash_rect.material
	var tween = create_tween()

	tween.tween_property(
		mat,
		"shader_parameter/pulse_strength",
		0.45,
		0.12
	)

	tween.tween_property(
		mat,
		"shader_parameter/pulse_strength",
		0.25,
		0.25
	)

func _shake_node(
	strength: float = 4.0,
	duration: float = 0.12,
	steps: int = 5
):
	if shake_tween and shake_tween.is_running():
		shake_tween.kill()
		root.position = shake_origin

	shake_tween = create_tween()

	for i in steps:
		var offset = Vector2(
			randf_range(-strength, strength),
			randf_range(-strength, strength)
		)

		shake_tween.tween_property(
			root,
			"position",
			shake_origin + offset,
			duration / steps
		).set_ease(Tween.EASE_IN_OUT)

	shake_tween.tween_property(
		root,
		"position",
		shake_origin,
		duration / steps
	)

func play_game_over():
	var mat: ShaderMaterial = flash_rect.material

	game_over_label.visible = true
	game_over_label.modulate.a = 0.0
	white_flash.color = Color(1, 1, 1, 0)

	# --- BEAT 1: Impact freeze ---
	_shake_node()
	Engine.time_scale = 0.15
	await get_tree().create_timer(0.06).timeout
	Engine.time_scale = 1.0

	var tween = create_tween()

	# --- BEAT 2: Dunia drain warna (0.0 → 0.8s) ---
	# Heartbeat berhenti
	tween.tween_property(mat, "shader_parameter/pulse_strength", 0.0, 0.3)

	# Desaturasi perlahan — feel "nyawa keluar"
	tween.parallel().tween_property(
		mat, "shader_parameter/desaturate", 1.0, 1.8
	).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)

	# Vignette collapse pelan
	tween.parallel().tween_property(
		mat, "shader_parameter/collapse", 0.9, 1.4
	).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)

	# --- BEAT 3: Gelap total (mulai di 1.4s) ---
	tween.tween_property(
		mat, "shader_parameter/darkness", 1.0, 0.9
	).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)

	# Pause sebentar di kegelapan
	tween.tween_interval(0.45)

	# --- BEAT 4: Game Over title muncul dari gelap ---
	tween.parallel().tween_property(
		game_over_label, "modulate:a", 1.0, 1.2
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

	# Gelap sedikit surut supaya label terbaca
	tween.parallel().tween_property(
		mat, "shader_parameter/darkness", 0.75, 1.2
	).set_ease(Tween.EASE_OUT)

func play_game_over_fade_out(duration := 1.2):
	var mat : ShaderMaterial = flash_rect.material
	var tween = create_tween()

	# GAME OVER TEXT HILANG
	tween.tween_property(
		game_over_label,
		"modulate:a",
		0.0,
		duration * 0.35
	).set_ease(Tween.EASE_IN)

	# BLOOD COLLAPSE MEMBUKA
	tween.parallel().tween_property(
		mat,
		"shader_parameter/collapse",
		0.0,
		duration * 0.8
	).set_ease(Tween.EASE_OUT)

	# HEARTBEAT KEMBALI NORMAL
	tween.parallel().tween_property(
		mat,
		"shader_parameter/pulse_strength",
		0.25,
		duration * 0.6
	).set_ease(Tween.EASE_OUT)
	
	# WHITE FLASH FADE
	tween.parallel().tween_property(
		white_flash,
		"color:a",
		0.0,
		duration
	).set_ease(Tween.EASE_IN_OUT)
	
	await tween.finished

	# RESET STATE		
	mat.set_shader_parameter("death_glow", 0.0)
	mat.set_shader_parameter("desaturate", 0.0)
	mat.set_shader_parameter("darkness", 0.0)
	mat.set_shader_parameter("collapse", 0.0)
	mat.set_shader_parameter("intensity", 0.0)
	mat.set_shader_parameter("pulse_strength", 0.25)
	
	white_flash.color.a = 0.0
	game_over_label.visible = false
	last_strike = 0
