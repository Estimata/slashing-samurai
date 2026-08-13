extends Node2D

@onready var cloud := $Cloud
@onready var background := $Background
@onready var foreground := $Foreground

func _ready() -> void:
	GameData.game_state_changed.connect(_on_game_state_changed)
	enable_background_movement(false)
	
func _on_game_state_changed(state: GameData.GameState):
	match state:
		GameData.GameState.IDLE:
			enable_background_movement(false)
		GameData.GameState.BATTLE:
			enable_background_movement(true)
	
func enable_background_movement(enabled: bool):
	if enabled:
		cloud.autoscroll.x = -10
		background.autoscroll.x = -80
		foreground.autoscroll.x = -100
	else:
		for child in get_children():
			if child is not Parallax2D:
				continue
				
			child.autoscroll.x = 0
		cloud.autoscroll.x = -10
