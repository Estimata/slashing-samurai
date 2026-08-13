extends Control

const MAX_SAFE_COORD := 1_000_000

@export var name_form: LineEdit
@export var destination_form: LineEdit
@export var find_button: Button
@export var teleport_button: Button
@export var return_button: Button

@onready var api: API = %API
@onready var player := %Player
@onready var error_warning := $ErrorWarning
@onready var origin_player_position = player.global_position.x

var destination: float
var warning_tween: Tween

func _ready() -> void:
	destination_form.text_changed.connect(_on_destination_changed)
	_update_teleport_state()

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

	# delay biar kebaca
	warning_tween.tween_interval(2.0)

	# fade out pelan
	warning_tween.tween_property(error_warning, "modulate:a", 0.0, 0.6)

	warning_tween.tween_callback(func():
		error_warning.hide()
		error_warning.position = origin
	)

func _set_form_editable(enable: bool):
	name_form.editable = enable
	destination_form.editable = enable
	find_button.disabled = not enable
	return_button.disabled = not enable
	
	_update_teleport_state()

func _on_destination_changed(new_text: String) -> void:
	var cleaned := ""
	for c in new_text:
		if c.is_valid_int():
			cleaned += c
	
	if cleaned != new_text:
		destination_form.text = cleaned
		destination_form.caret_column = cleaned.length()
	
	_update_teleport_state()

func _update_teleport_state() -> void:
	teleport_button.disabled = not _is_valid(false)

func _is_valid(show_warning := true) -> bool:
	var text := destination_form.text.strip_edges()
	
	if text == "":
		if show_warning:
			_show_warning(tr("Tidak ada tujuan"))
		return false
	
	if not text.is_valid_int():
		if show_warning:
			_show_warning(tr("must_number"))
		return false
	
	var value := int(text)
	
	if value < 0:
		if show_warning:
			_show_warning(tr("negative_not_allowed"))
		return false
	
	if value > MAX_SAFE_COORD:
		if show_warning:
			_show_warning(tr("too_far"))
		return false
	
	var current_pos := int(player.global_position.x / 32)
	if value == current_pos:
		if show_warning:
			_show_warning(tr("already_here"))
		return false
	
	return true

func _on_return_button_button_up() -> void:
	name_form.text = ""
	destination_form.text = ""
	hide()

func _on_find_player_button_button_up() -> void:
	if name_form.text.strip_edges() == "":
		_show_warning(tr("name_required"))
		return
	
	_set_form_editable(false)
	find_button.text = tr("searching") + "..."
	
	var res = await api.find_player_location(name_form.text)
	
	_set_form_editable(true)
	find_button.text = tr("find")
	
	if not res.ok:
		if res.error == "network_error":
			_show_warning(tr("network_error"))
		else:
			_show_warning(tr("error"))
			
		return
	
	if res.data.is_empty():
		_show_warning(tr("player_not_found"))
		return
		
	var npc = res.data[0]
	
	destination_form.text = str(absi((npc["pos_x"] - origin_player_position) / 32))
	_update_teleport_state()

func _on_teleport_button_button_up() -> void:
	if not _is_valid(true):
		return
		
	var value := int(destination_form.text)
	player.global_position.x = -value * 32 + origin_player_position
	
	name_form.text = ""
	destination_form.text = ""
	hide()

func _on_visibility_changed() -> void:
	_update_teleport_state()

func _on_name_line_edit_focus_entered() -> void:
	await get_tree().process_frame
	position.y = -32
	
func _on_destination_line_edit_focus_entered() -> void:
	await get_tree().process_frame
	position.y = -104

func _on_focus_exited():
	position.y = 0
