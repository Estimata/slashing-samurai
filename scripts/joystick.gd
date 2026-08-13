extends Control

@onready var base := $Base
@onready var knob := $Knob

@onready var knob_origin_position: Vector2 = knob.position

var max_radius := 40
var direction := Vector2.ZERO
var dragging := false

func _on_base_gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		dragging = event.pressed
			
		if not dragging:
			_reset()

	elif event is InputEventScreenDrag and dragging:
		var pos = get_global_mouse_position() - global_position
		
		if pos.length() > max_radius:
			pos = pos.normalized() * max_radius
		
		knob.position = pos + knob_origin_position
		direction = pos / max_radius

func _reset():
	knob.position = knob_origin_position 
	direction = Vector2.ZERO
