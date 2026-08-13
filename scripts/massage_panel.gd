extends Control

@export var root: Node2D
@export var name_form: LineEdit
@export var bark_form: LineEdit
@export var dialogue_form: TextEdit
@export var is_cat_toggle: CheckButton
@export var cancel_button: Button
@export var create_button: Button
@export var unlock_button: Button

@onready var api := %API
@onready var error_warning := $ErrorWarning

const MAX_CHARS = 200

var old_text = ""
var warning_tween: Tween

var offset_position := 0

func _ready():
	GameData.position_unlocked.connect(_on_position_unlocked)
	
func _on_cancel_button_button_up() -> void:
	_reset_forms()
	hide()

func _reset_forms():
	name_form.text = ""
	bark_form.text = ""
	dialogue_form.text = ""
	is_cat_toggle.button_pressed = false

func _set_form_editable(is_editable: bool):
	name_form.editable = is_editable
	bark_form.editable = is_editable
	dialogue_form.editable = is_editable
	is_cat_toggle.disabled = not is_editable
	cancel_button.disabled = not is_editable
	create_button.disabled = not is_editable

func _show_warning(text: String) -> void:
	if warning_tween and warning_tween.is_running():
		warning_tween.kill()

	error_warning.text = text
	error_warning.modulate.a = 1.0
	error_warning.show()

	var origin = error_warning.position

	warning_tween = create_tween()

	# blink sekali
	warning_tween.tween_property(error_warning, "modulate:a", 0.0, 0.08)
	warning_tween.tween_property(error_warning, "modulate:a", 1.0, 0.08)

	# getar kecil
	var shake_strength := 4.0
	for i in 6:
		var offset = Vector2(
			randf_range(-shake_strength, shake_strength),
			randf_range(-shake_strength, shake_strength)
		)
		warning_tween.tween_property(error_warning, "position", origin + offset, 0.03)

	warning_tween.tween_property(error_warning, "position", origin, 0.05)

	# delay (biar kebaca dulu)
	warning_tween.tween_interval(2.0)

	# fade out pelan
	warning_tween.tween_property(error_warning, "modulate:a", 0.0, 0.6)

	warning_tween.tween_callback(func():
		error_warning.hide()
		error_warning.position = origin
	)

func _on_text_edit_gui_input(event: InputEvent) -> void:
	if dialogue_form.text.length() < MAX_CHARS:
		return
	
	if event is InputEventKey and event.pressed:
		var k = event.keycode
		var ctrl = event.ctrl_pressed
		
		var allowed := [
			KEY_BACKSPACE, KEY_DELETE,
			KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN,
			KEY_HOME, KEY_END, KEY_PAGEUP, KEY_PAGEDOWN,
			KEY_ESCAPE, KEY_ENTER
		]
		
		var is_copy = ctrl and k == KEY_C
		var is_cut  = ctrl and k == KEY_X
		var is_all  = ctrl and k == KEY_A
		var is_nav  = event.shift_pressed 
		
		if k not in allowed and not is_copy and not is_cut and not is_all and not is_nav:
			get_viewport().set_input_as_handled()

func _on_text_edit_text_changed() -> void:
	var old_index := _get_caret_index()

	var t = dialogue_form.text

	t = t.replace("\r\n", "\n").replace("\r", "\n")

	var clean := ""
	for c in t:
		if c == "\n" or (c.unicode_at(0) >= 32 and c.unicode_at(0) != 127):
			clean += c

	if clean.length() > MAX_CHARS:
		clean = clean.substr(0, MAX_CHARS)

	if clean != dialogue_form.text:
		dialogue_form.text = clean
		var new_index = min(old_index, clean.length())
		_set_caret_from_index(new_index)

func _get_caret_index() -> int:
	var idx := 0
	for i in range(dialogue_form.get_caret_line()):
		idx += dialogue_form.get_line(i).length() + 1
	return idx + dialogue_form.get_caret_column()

func _set_caret_from_index(index: int):
	var remaining := index
	
	for i in range(dialogue_form.get_line_count()):
		var line_len = dialogue_form.get_line(i).length()
		
		if remaining <= line_len:
			dialogue_form.set_caret_line(i)
			dialogue_form.set_caret_column(remaining)
			return
		
		remaining -= line_len + 1
	
	dialogue_form.set_caret_line(dialogue_form.get_line_count() - 1)
	dialogue_form.set_caret_column(dialogue_form.get_line(dialogue_form.get_line_count() - 1).length())

func _on_create_button_button_up() -> void:
	if not _validate_data():
		return
	
	_set_form_editable(false)
	create_button.text = tr("loading") + "..."
	
	var res = await api.add_message(
		name_form.text.strip_edges(), 
		bark_form.text.strip_edges(),
		dialogue_form.text.strip_edges(),
		is_cat_toggle.button_pressed
	)
	
	if not res.ok:
		_set_form_editable(true)
		create_button.text = tr("create")
		
		if res.error == "duplicate" or res.error == "conflict":
			_show_warning(tr("name_existed"))
		elif res.error == "network_error":
			_show_warning(tr("network_error"))
		else:
			_show_warning(tr("error"))
		return
	
	_reset_forms()
	_set_form_editable(true)
	create_button.text = tr("create")
	
	GameData.is_message_created = true
	
	hide()

func _validate_data() -> bool:
	if name_form.text.strip_edges() == "":
		_show_warning(tr("name_required"))
		return false
	
	if name_form.text.strip_edges().length() < 3:
		_show_warning(tr("name_too_short"))
		return false
	
	if bark_form.text.strip_edges() == "":
		_show_warning(tr("bark_required"))
		return false
	
	if dialogue_form.text.strip_edges() == "":
		_show_warning(tr("dialogue_required"))
		return false
	
	return true

func _on_position_unlocked(is_unclocked):
	if is_unclocked:
		unlock_button.hide()
	else:
		unlock_button.show()

func _on_unlock_button_button_up() -> void:
	_show_warning(tr("try_again_later"))

func _on_name_line_edit_focus_entered() -> void:
	await get_tree().process_frame
	position.y = -24

func _on_bark_line_edit_focus_entered() -> void:
	await get_tree().process_frame
	position.y = -80

func _on_dialogue_text_edit_focus_entered() -> void:
	await get_tree().process_frame
	position.y = -136

func _on_focus_exited():
	position.y = 0
