extends CanvasLayer
class_name UIManager

@onready var battle_gui := %BattleGUI
@onready var main_menu := %MainMenu
@onready var roam_gui := %RoamGUI

func _on_start_button_button_up() -> void:
	GameData.change_state(GameData.GameState.BATTLE)
	GameData.reset_score()
	switch_main_menu_and_gui()
	
func _on_roam_button_button_up() -> void:
	GameData.change_state(GameData.GameState.ROAM)
	switch_main_menu_and_roam()

func switch_main_menu_and_gui():
	main_menu.visible = not main_menu.visible
	battle_gui.visible = not battle_gui.visible

func switch_main_menu_and_roam():
	main_menu.visible = not main_menu.visible
	roam_gui.visible = not roam_gui.visible
	
