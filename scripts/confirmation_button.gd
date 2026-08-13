extends PanelContainer

signal confirmed(result: bool)

@export var message_label: Label

func confirming(text: String = "") -> bool:
	message_label.hide()
	if text:
		message_label.show()
		message_label.text = text
		
	show()
	return await confirmed
	
func _on_cancel_button_button_up() -> void:
	emit_signal("confirmed", false)

func _on_confirm_button_button_up() -> void:
	emit_signal("confirmed", true)
