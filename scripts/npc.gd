extends Area2D
class_name NPC

signal npc_interacted(npc_info: Dictionary)

@export var initial_player_name: String
@export_multiline var initial_bark: String
@export_multiline var initial_dialogue: String
@export var initial_is_cat: bool = false
@export var is_sprite_fliped: bool = false
@export var can_roam: bool = true

@onready var samurai_sprite := %SamuraiSprite
@onready var cat_sprite := $CatSprite
@onready var name_label := %NameLabel
@onready var interaction_button := %InteractButton
@onready var bark_panel := %BarkPanel
@onready var bark_text := %RichTextLabel
@onready var high_score_label := %HighScoreLabel

var pos_origin: Vector2
var player_name: String
var bark: String
var dialogue: String
var is_cat := false
var no_high_score := false

var roaming_timer := randf_range(0.0, 10.0)
var roaming := false

const ROAMING_COOLDOWN := 10.0
const LIMIT_TOP := 264
const LIMIT_BOTTOM := 356.0
const SPEED := 100
const BARK_COOLDOWN_MIN := 8.0
const BARK_COOLDOWN_MAX := 18.0
const BARK_DISPLAY_DURATION := 3.5
const TYPEWRITER_SPEED := 0.04

var roaming_target: Vector2
var roaming_direction: Vector2
var in_interaction := false

var bark_timer := randf_range(5.0, 15.0)
var bark_display_timer := 0.0
var typewriter_tween: Tween

func _ready() -> void:
	_flip_sprite(is_sprite_fliped)
	setup(
		global_position, 
		initial_player_name, 
		initial_bark, 
		initial_dialogue, 
		initial_is_cat, 
		0
	)

func _process(delta: float) -> void:
	_update_roaming(delta)
	_play_animation()

	if in_interaction:
		return

	if bark_panel.visible:
		bark_display_timer -= delta
		if bark_display_timer <= 0.0:
			_hide_bark()
	else:
		bark_timer -= delta
		if bark_timer <= 0.0:
			_show_bark()

func _update_roaming(delta: float) -> void:
	if not can_roam:
		return
	
	if roaming:
		if in_interaction:
			return
		global_position += roaming_direction * SPEED * delta
		if global_position.distance_to(roaming_target) < 10.0:
			roaming = false
			roaming_timer = ROAMING_COOLDOWN
	else:
		roaming_timer -= delta
		if roaming_timer <= 0.0:
			_roam_around()

func _roam_around() -> void:
	var target_x := randf_range(pos_origin.x - 300.0, pos_origin.x + 300.0)
	var target_y := randf_range(LIMIT_TOP, LIMIT_BOTTOM)
	roaming_target = Vector2(target_x, target_y)
	roaming_direction = (roaming_target - global_position).normalized()
	
	if roaming_direction.x != 0.0:
		_flip_sprite(roaming_direction.x < 0.0)

	roaming = true

func _flip_sprite(is_fliped: bool):
	if is_cat:
		cat_sprite.flip_h = is_fliped
	else:
		samurai_sprite.flip_h = is_fliped
		
func _play_animation() -> void:
	if in_interaction:
		if is_cat:
			cat_sprite.play("idle")
		else:
			samurai_sprite.play("idle")
		return
	
	if is_cat:
		cat_sprite.play("walk" if roaming else "idle")
	else:
		samurai_sprite.play("run" if roaming else "idle")

func _show_bark() -> void:
	if bark.is_empty():
		return

	bark_panel.show()
	bark_text.text = ""

	if typewriter_tween:
		typewriter_tween.kill()
	typewriter_tween = create_tween()

	for i in bark.length():
		typewriter_tween.tween_callback(
			func(): bark_text.text += bark[bark_text.text.length()]
		).set_delay(TYPEWRITER_SPEED)

	bark_display_timer = BARK_DISPLAY_DURATION + bark.length() * TYPEWRITER_SPEED

func _hide_bark() -> void:
	if typewriter_tween:
		typewriter_tween.kill()
	bark_panel.hide()
	bark_timer = randf_range(BARK_COOLDOWN_MIN, BARK_COOLDOWN_MAX)

func setup(
	p_pos_origin: Vector2, 
	p_name: String, 
	p_bark: String, 
	p_dialogue: String, 
	p_is_cat: bool, 
	high_score: int
) -> void:
	pos_origin = p_pos_origin
	player_name = p_name
	bark = p_bark
	dialogue = p_dialogue
	is_cat = p_is_cat
	
	name_label.text = p_name
	high_score_label.text = str(high_score)
	global_position = p_pos_origin
	
	high_score_label.show()
	no_high_score = false
	if high_score <= 0 or high_score == null:
		high_score_label.hide()
		no_high_score = true
		
	samurai_sprite.show()
	cat_sprite.show()
	if is_cat:
		samurai_sprite.hide()
	else:
		cat_sprite.hide()

func _on_body_entered(_body: Node2D) -> void:
	high_score_label.hide()
	interaction_button.show()

func _on_body_exited(_body: Node2D) -> void:
	if not no_high_score:
		high_score_label.show()
		
	interaction_button.hide()

func _on_interact_button_button_up() -> void:
	npc_interacted.emit({
		"player_name": player_name,
		"dialogue": dialogue,
		"is_cat": is_cat,
	})
