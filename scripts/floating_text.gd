extends Label
class_name FloatingText

const FONT_SIZE := 8
const JUMP_HEIGHT := 30.0
const JUMP_DRIFT := 15.0
const FALL_SPEED := 300.0

func _init(p_text: String, pos: Vector2, color: Color = Color.WHITE) -> void:
	text = p_text
	global_position = pos
	add_theme_font_size_override("font_size", FONT_SIZE)
	add_theme_color_override("font_color", color)
	rotation = randf_range(-0.2, 0.2)

func _ready() -> void:
	position -= size / 2
	var drift := randf_range(-JUMP_DRIFT, JUMP_DRIFT)
	var target_pos := position + Vector2(drift, -JUMP_HEIGHT)
	var fall_pos := target_pos + Vector2(0, JUMP_HEIGHT + get_viewport_rect().size.y + 200)

	var tween := create_tween()

	# Naik
	tween.tween_property(self, "position", target_pos, 0.25) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	# Pause sambil scale up — "segini dapatnya"
	tween.tween_property(self, "scale", Vector2.ONE * 1.4, 0.1) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(0.2)
	tween.tween_property(self, "scale", Vector2.ONE, 0.1) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

	# Turun + fade out
	tween.tween_property(self, "position", fall_pos, 0.5) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.5)

	tween.tween_callback(queue_free)
