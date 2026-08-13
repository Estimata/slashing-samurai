extends Control

@onready var message_setting_button := %MessageSettingButton
@onready var reset_button := %ResetButton
@onready var message_panel := %MessagePanel
@onready var roam_button := %RoamButton
@onready var confirmation_button := %ConfirmationButton
@onready var loading_screen := %LoadingScreen
@onready var language_setting := %LanguageSetting
@onready var highscore_label := %MainMenu/HighScoreLabel
@onready var credit_panel := $CreditPanel

const score_required := 15000

var random_words := [
	"lol",
	"mungkidi_handsome",
	"easy_challenge",
	"leave_message",
	"rofl",
	"tasty_whiskas",
	"hhh",
	"roaming_15k",
]

func _ready() -> void:
	if GameData.high_score > score_required:
		roam_button.disabled = false
		message_setting_button.show()
		
		if GameData.is_message_created:
			message_setting_button.hide()
			reset_button.show()
	
	highscore_label.text = "Highscore: " + str(GameData.high_score)
	
	GameData.game_over.connect(_on_game_over)
	GameData.message_created.connect(_on_message_created)

func _gui_input(event: InputEvent) -> void:
	if GameData.current_game_state != GameData.GameState.IDLE:
		return
		
	if event is InputEventScreenTouch and event.pressed:
		var tap_position = event.position
		
		VisualManager.create_floating_text(tr(random_words.pick_random()), tap_position)

func _on_message_setting_button_button_up() -> void:
	message_panel.show()

func _on_exit_button_button_up() -> void:
	var confirmation = await confirmation_button.confirming()
	if confirmation:
		get_tree().quit()
		
	confirmation_button.hide()

func _on_game_over():
	if GameData.high_score >= score_required:
		roam_button.disabled = false
		message_setting_button.show()
		if GameData.is_message_created:
			message_setting_button.hide()
			reset_button.show()
		
	highscore_label.text = "Highscore: " + str(GameData.high_score)
	
func _on_message_created(is_created: bool):	
	if not is_created:
		message_setting_button.show()
		reset_button.hide()
	else:
		message_setting_button.hide()
		reset_button.show()

func _on_reset_button_button_up() -> void:
	var confirmation = await confirmation_button.confirming(tr("progress_reset"))
	
	if confirmation:
		GameData.reset_progress()
		loading_screen.set_loading(true)
		await get_tree().create_timer(0.5).timeout
		loading_screen.set_loading(false)
		
	if not GameData.high_score >= score_required:
		roam_button.disabled = true
		message_setting_button.hide()
		reset_button.hide()
		
	highscore_label.text = "Highscore: " + str(GameData.high_score)
		
	confirmation_button.hide()

func _on_language_setting_button_up() -> void:
	if GameData.is_english:
		TranslationServer.set_locale("id")
		GameData.is_english = false
		VisualManager.create_floating_text("Indonesia", language_setting.global_position)
	else:
		TranslationServer.set_locale("eng")
		GameData.is_english = true 
		VisualManager.create_floating_text("English", language_setting.global_position)
		
	GameData.save_data()
	
func _on_credit_button_button_up() -> void:
	credit_panel.show()
	
func _on_return_button_button_up() -> void:
	credit_panel.hide()
