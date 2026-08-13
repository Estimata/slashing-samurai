extends Control

func create_floating_text(text: String, pos: Vector2):
	var floating_text = FloatingText.new(text, pos)
	add_child(floating_text)
