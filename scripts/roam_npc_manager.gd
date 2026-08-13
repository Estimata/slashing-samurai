extends Node2D

@export var npc_scene: PackedScene
@export var dialogue_interaction: DialogueInteraction 

@onready var player := %Player
@onready var api := %API
@onready var loading_screen := %LoadingScreen

@onready var origin_position = player.global_position.x

var npcs: Dictionary[int, NPC]
var special_npcs: Dictionary[String, NPC]

var previous_point := 0.0
var spawning := false
var loading := false

var spawn_distance := 5000
var spawn_grace_distance := 1000.0

func _ready() -> void:
	GameData.game_state_changed.connect(_on_game_state_changed)
	for npc in get_children():
		if npc is NPC:
			npc.npc_interacted.connect(_on_special_npc_interacted)
			special_npcs[npc.player_name] = npc

func _process(_delta: float) -> void:
	if GameData.current_game_state != GameData.GameState.ROAM:
		return
		
	var player_x = player.global_position.x
	
	if player_x > origin_position:
		return
		
	if _is_far_outside(player_x):
		await _hard_reload(player_x)
		return

	if spawning:
		_handle_loading_while_spawning(player_x)
		return

	_handle_loading_reset()

	if _is_outside(player_x):
		previous_point = player_x
		_spawn_npcs()

func _is_outside(x: float) -> bool:
	return abs(x - previous_point) > spawn_distance

func _is_far_outside(x: float) -> bool:
	return abs(x - previous_point) > spawn_distance + spawn_grace_distance

func _handle_loading_while_spawning(x: float) -> void:
	if abs(x - previous_point) <= spawn_grace_distance:
		return
	
	if not loading:
		loading = true
		loading_screen.set_loading(true)

func _handle_loading_reset() -> void:
	if not loading:
		return
	
	loading = false
	loading_screen.set_loading(false)

func _hard_reload(player_x: float) -> void:
	loading_screen.set_loading(true)
	previous_point = player_x
	await _spawn_npcs()
	loading_screen.set_loading(false)

func _spawn_npcs() -> void:
	if spawning:
		return
	
	spawning = true

	var res = await api.get_all_player_in_limit(
		previous_point,
		spawn_distance + spawn_grace_distance
	)

	if not res.ok:
		spawning = false
		return

	var fetched_ids: Dictionary[int, bool] = {}
	for info in res.data:
		fetched_ids[info["id"]] = true

	for id in npcs.keys():
		if not fetched_ids.has(id):
			npcs[id].queue_free()
			npcs.erase(id)

	for info in res.data:
		if npcs.has(info["id"]):
			continue
		
		var npc: NPC = npc_scene.instantiate()
		add_child(npc)

		npc.setup(
			Vector2(info["pos_x"], info["pos_y"]),
			info["player_name"],
			info["player_bark"],
			info["player_dialogue"],
			info["is_cat"],
			info["high_score"]
		)

		npc.npc_interacted.connect(_on_npc_interacted)
		npcs[info["id"]] = npc

	spawning = false

func _on_npc_interacted(npc_info):
	for npc in npcs.values():
		npc.in_interaction = true
		npc.bark_panel.hide()

	dialogue_interaction.setup(
		npc_info["player_name"],
		npc_info["dialogue"],
		npc_info["is_cat"]
	)

	dialogue_interaction.show_dialogue()
	await dialogue_interaction.dialogue_finished

	for npc in npcs.values():
		npc.in_interaction = false
		
func _on_special_npc_interacted(npc_info):
	for npc in special_npcs.values():
		npc.in_interaction = true
		npc.bark_panel.hide()

	dialogue_interaction.setup(
		npc_info["player_name"],
		npc_info["dialogue"],
		npc_info["is_cat"]
	)

	dialogue_interaction.show_dialogue()
	await dialogue_interaction.dialogue_finished

	for npc in special_npcs.values():
		npc.in_interaction = false
	
func _delete_all_npcs():
	for npc in npcs.values():
		npc.queue_free()
	npcs.clear()

func _on_game_state_changed(state):
	match state:
		GameData.GameState.ROAM:
			await _hard_reload(player.global_position.x)
		_:
			_delete_all_npcs()
			player.reset_state()
