extends Node

signal game_state_changed(state: GameState)
signal score_updated(value: int)
signal game_over
signal message_created(value: bool)
signal position_unlocked(value: bool)

enum GameState {
	IDLE,
	BATTLE,
	ROAM
}

const SAVE_PATH := "user://save.cfg"

var current_game_state := GameState.IDLE
var high_score := 0

var score := 0
var player_dmg := 100

var normal_speed := 100

var is_english := true

var is_message_created := false:
	set(value):
		is_message_created = value
		save_data()
		message_created.emit(value)

var is_position_unlocked := false:
	set(value):
		is_position_unlocked = value
		save_data()
		position_unlocked.emit(value)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	game_over.connect(_on_game_over)
	load_data()
	
	if TranslationServer.get_locale().begins_with("id"):
		TranslationServer.set_locale("id")
		is_english = false
	else:
		TranslationServer.set_locale("eng")
		is_english = true

func change_state(state: GameState):
	current_game_state = state
	game_state_changed.emit(state)
	
func reset_score():
	score = 0
	score_updated.emit(score)
	
func add_score(value):
	score += value
	if score > high_score:
		high_score = score
	score_updated.emit(score)

func reset_progress():
	high_score = 0
	is_message_created = false
	is_position_unlocked = false
	save_data()

func _on_game_over():
	save_data()
	
func save_data():
	var config := ConfigFile.new()
	config.set_value("game", "high_score", high_score)
	config.set_value("game", "is_message_created", is_message_created)
	config.set_value("game", "is_position_unlocked", is_position_unlocked)
	config.set_value("game", "language", TranslationServer.get_locale())
	config.save(SAVE_PATH)

func load_data():
	var config := ConfigFile.new()
	var err = config.load(SAVE_PATH)
	
	if err == OK:
		high_score = config.get_value("game", "high_score", 0)
		is_message_created = config.get_value("game", "is_message_created", false)
		is_position_unlocked = config.get_value("game", "is_position_unlocked", false)
		TranslationServer.set_locale(config.get_value("game", "language", OS.get_locale()))
