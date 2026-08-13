extends Node2D

signal enemy_striked(value: int)

@export var slash_trail_scene: PackedScene
@export var slash_sfx: AudioStream
@export var sheathed_sfx: AudioStream

@onready var player_sprite := $%PlayerSprite
@onready var ui_manager := %UIManager
@onready var gui := %BattleGUI
@onready var vfx := %VFX
@onready var character_viewport := %CharacterViewport

var start_point: Vector2
var end_point: Vector2
var touch_start_time: float = 0.0

const MIN_SWIPE_DISTANCE: float = 100.0
const MAX_SWIPE_DURATION: float = 0.6

var attack_cooldown := 1.0
var attack_timer := 0.0

var in_cooldown := false

var enemy_strike := 0:
	set(value):
		enemy_strike = value
		enemy_striked.emit(value)

var enemy_strike_timer: Timer

func _ready() -> void:
	GameData.game_state_changed.connect(_on_game_state_changed)
	GameData.game_over.connect(_on_game_over)
	player_sprite.play("idle")

	character_viewport.world_2d = get_viewport().world_2d
	
func _process(delta: float) -> void:
	if GameData.current_game_state != GameData.GameState.BATTLE:
		return
		
	if attack_timer > 0:
		attack_timer -= delta
		gui.update_attack_cooldown(attack_timer)
	
	if attack_timer <= sheathed_sfx.get_length():
		if in_cooldown:
			AudioManager.play_sfx(sheathed_sfx)
			in_cooldown = false
			
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		var focused = get_viewport().gui_get_focus_owner()
		
		if focused:
			if not focused.get_global_rect().has_point(event.position):
				focused.release_focus()
				DisplayServer.virtual_keyboard_hide()
				
func _unhandled_input(event: InputEvent) -> void:		
	if GameData.current_game_state != GameData.GameState.BATTLE:
		return
		
	if event is InputEventScreenTouch:
		if event.pressed:
			start_point = event.position
			touch_start_time = Time.get_ticks_msec() / 1000.0
			return
			
		end_point = event.position
		_slash()

func _on_game_state_changed(state: GameData.GameState):
	match state:
		GameData.GameState.IDLE:
			player_sprite.play("idle")
		GameData.GameState.BATTLE:
			player_sprite.play("run")

func _is_valid_slash() -> bool:
	var distance := start_point.distance_to(end_point)
	var duration := (Time.get_ticks_msec() / 1000.0) - touch_start_time
	
	if distance < MIN_SWIPE_DISTANCE:
		_on_invalid_slash(tr("too_short"))
		return false
	
	if duration > MAX_SWIPE_DURATION:
		_on_invalid_slash(tr("too_slow"))
		return false
	
	return true

func _on_invalid_slash(reason: String) -> void:
	var middle = (start_point + end_point) / 2
	VisualManager.create_floating_text(reason, middle)

func _slash() -> void:
	if not _is_valid_slash():
		return
		
	if attack_timer > 0:
		_on_invalid_slash(tr("cooldown"))
		return
	
	AudioManager.play_sfx(slash_sfx)
	
	in_cooldown = true
	_play_attack()
	_create_slash_trail()
	
	var distance := start_point.distance_to(end_point)
	attack_timer = clamp(
		remap(distance, 0, 300, 0, attack_cooldown),
		0,
		attack_cooldown
	)
	
	gui.update_attack_cooldown(attack_timer)
		
func _play_attack() -> void:
	player_sprite.play("attack")	
	await player_sprite.animation_finished
	player_sprite.play("run")
	
func _create_slash_trail() -> void:
	var slash := slash_trail_scene.instantiate()
	slash.enemy_slashed.connect(vfx.play_hit_effect)
	slash.cat_slashed.connect(vfx.play_doom_effect)
	add_child(slash)
	slash.create_trail(start_point, end_point)

func _on_border_area_entered(area: Area2D) -> void:
	area.queue_free()
	
	if (
		GameData.current_game_state != GameData.GameState.BATTLE or
		area is not Enemy
	):
		return
		
	if enemy_strike > 2:
		GameData.game_over.emit()
		return
		
	if enemy_strike <= 0:
		_create_strike_timer()
		
	enemy_strike += 1
	vfx.play_strike_effect(enemy_strike) 

func _on_game_over():
	GameData.change_state(GameData.GameState.IDLE)
	vfx.play_game_over()
	await get_tree().create_timer(5.0).timeout
	vfx.play_game_over_fade_out()
	ui_manager.switch_main_menu_and_gui()
	enemy_strike = 0
	if enemy_strike_timer:
		enemy_strike_timer.queue_free()
	
func _create_strike_timer():
	var timer = Timer.new()
	timer.autostart = true
	timer.wait_time = 10.0
	timer.timeout.connect(_on_strike_timer_timeout.bind(timer))
	enemy_strike_timer = timer
	add_child(timer)

func _on_strike_timer_timeout(timer):
	enemy_strike -= 1
	if enemy_strike <= 0:
		timer.queue_free()
