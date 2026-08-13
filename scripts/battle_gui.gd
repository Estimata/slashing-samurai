extends Control

@onready var score_label := %ScoreLabel
@onready var attack_cooldown_bar := %AttackCooldownBar
@onready var pause_button := %PauseButton
@onready var pause_panel := %PausePanel

func _ready() -> void:
	GameData.score_updated.connect(_update_score)
	GameData.game_state_changed.connect(_on_game_state_changed)

func _update_score(score):
	score_label.text = str(score)
	
func update_attack_cooldown(value):
	attack_cooldown_bar.value = value
	
func _on_game_state_changed(state):
	match state:
		GameData.GameState.IDLE:
			pause_button.disabled = true
		GameData.GameState.BATTLE:
			pause_button.disabled = false

func _on_pause_button_button_up() -> void:
	get_tree().paused = true
	pause_panel.show()

func _on_resume_button_button_up() -> void:
	get_tree().paused = false
	pause_panel.hide()

func _on_quit_button_button_up() -> void:
	get_tree().paused = false
	pause_button.disabled = true
	pause_panel.hide()
	GameData.game_over.emit()
