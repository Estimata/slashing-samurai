extends ColorRect

@onready var loading_label := $Label

var loading_tween: Tween

func set_loading(enable: bool):
	visible = enable
	get_tree().paused = enable
	
	if enable:
		_start_loading_animation()
	else:
		_stop_loading_animation()
	

func _start_loading_animation():
	loading_label.text = tr("loading")
	
	loading_tween = create_tween()
	loading_tween.set_loops()
	
	loading_tween.tween_callback(_update_loading_text).set_delay(0.5)

func _stop_loading_animation():
	if loading_tween:
		loading_tween.kill()
	loading_label.text = tr("loading")

func _update_loading_text():
	var base = tr("loading")
	var dot_count = (loading_label.text.length() - base.length()) % 3 + 1
	loading_label.text = base + ".".repeat(dot_count)
