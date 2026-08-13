extends Control
class_name DialogueInteraction

signal dialogue_finished

@export var name_label: Label
@export var dialogue_text: RichTextLabel
@export var portrait: TextureRect

@onready var dialogue_box := $DialogueBox

var _base_y: float
var _tween: Tween

func _ready():
	_base_y = position.y
	hide()

func _input(event: InputEvent) -> void:	
	if event is InputEventScreenTouch and event.pressed:
		if not dialogue_box.get_global_rect().has_point(event.position):
			if dialogue_text.visible_ratio < 1.0:
				_skip_typewriter()
			else:
				_hide_dialogue()

func setup(char_name: String, dialogue: String, _is_cat: bool):
	name_label.text = char_name
	dialogue_text.text = dialogue
	dialogue_text.visible_ratio = 0.0
	
	if portrait:
		pass

func show_dialogue():
	dialogue_text.scroll_to_line(0)
	position.y = _base_y + 80.0
	modulate.a = 0.0
	show()
	
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel(true)
	
	# Slide up + fade in bersamaan
	_tween.tween_property(self, "position:y", _base_y, 0.45)\
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	_tween.tween_property(self, "modulate:a", 1.0, 0.3)\
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	
	await _tween.finished
	_play_typewriter()

func _play_typewriter():
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(dialogue_text, "visible_ratio", 1.0, 1.8)\
		.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)

func _skip_typewriter():
	if dialogue_text.visible_ratio < 1.0:
		if _tween:
			_tween.kill()
		dialogue_text.visible_ratio = 1.0

func _hide_dialogue():
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel(true)
	
	_tween.tween_property(self, "position:y", _base_y + 60.0, 0.3)\
		.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)
	_tween.tween_property(self, "modulate:a", 0.0, 0.25)\
		.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	
	await _tween.finished
	hide()
	
	dialogue_finished.emit()
