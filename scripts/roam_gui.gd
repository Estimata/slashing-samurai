extends Control

@export var player: Player
@export var ui_manager: UIManager
@export var destination_form: LineEdit

@onready var distance_label := $DistanceLabel
@onready var search_panel := $SearchPanel

@onready var start_distance := player.global_position.x

var distance := 0.0

func _process(_delta: float) -> void:
	distance = (player.global_position.x - start_distance) / 32
	distance_label.text = str(absi(distance))

func _on_return_button_button_up() -> void:
	GameData.change_state(GameData.GameState.IDLE)
	ui_manager.switch_main_menu_and_roam()

func _on_search_button_button_up() -> void:
	destination_form.placeholder_text = str(absi(distance))
	search_panel.show()
