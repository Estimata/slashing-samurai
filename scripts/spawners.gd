extends Node2D

@export var skeleton_scene: PackedScene
@export var bird_scene: PackedScene
@export var coin_scene: PackedScene
@export var cat_scene: PackedScene

@export var bird_warning: AtlasTexture

@onready var spawner_1 := $Spawner_1
@onready var spawner_2 := $Spawner_2

var timers: Dictionary[String, Timer] = {}
var score_conditions: Dictionary = {}

# --- Data-driven milestones ---
const SCORE_MILESTONES: Array[Dictionary] = [
	{ "score": 500,  "action": "set_wait", "timer": "skeleton_spawner", "value": 2.7 },
	{ "score": 1500, "action": "create_timer", "name": "bird_spawner", "interval": 10.0, "callable": "_spawn_bird" },
	{ "score": 2000, "action": "set_wait", "timer": "bird_spawner", "value": 7.0 },
	{ "score": 2500, "action": "create_timer", "name": "cat_spawner", "interval": 30.0, "callable": "_spawn_cat" },
	{ "score": 5000, "action": "set_wait", "timer": "bird_spawner", "value": 5.0 },
	{ "score": 5000, "action": "set_wait", "timer": "cat_spawner", "value": 20.0 },
	{ "score": 8000, "action": "create_timer", "name": "coin_wave_spawner", "interval": 15.0, "callable": "_spawn_coin_wave" },
	{ "score": 10000, "action": "set_wait", "timer": "skeleton_spawner", "value": 1.5 },
	{ "score": 10000, "action": "set_wait", "timer": "cat_spawner", "value": 12.0 },
]

func _ready() -> void:
	GameData.game_state_changed.connect(_on_game_state_changed)
	GameData.score_updated.connect(_on_score_updated)

func _on_game_state_changed(state: GameData.GameState) -> void:
	match state:
		GameData.GameState.BATTLE:
			_create_timer("skeleton_spawner", 3.0, _spawn_skeleton)
			_create_timer("coin_spawner", 10.0, _spawn_horizontal_coins)
		GameData.GameState.IDLE:
			for timer in timers.values():
				timer.queue_free()
			score_conditions.clear()
			timers.clear()

func _on_score_updated(score: int) -> void:
	if not _in_battle():
		return

	for milestone in SCORE_MILESTONES:
		var key = str(milestone.score) + "_" + milestone.get("timer", milestone.get("name", ""))
		if score >= milestone.score and not score_conditions.get(key, false):
			score_conditions[key] = true
			_apply_milestone(milestone)

func _apply_milestone(m: Dictionary) -> void:
	match m.action:
		"set_wait":
			if timers.has(m.timer):
				timers[m.timer].wait_time = m.value
		"create_timer":
			if not timers.has(m.name):
				_create_timer(m.name, m.interval, Callable(self, m.callable))

func _get_enemy_stats(type: Enemy.Types, base_hp: int, base_speed: int, base_score: int) -> Dictionary:
	var stage := floori(GameData.score / 3000.0)
	if GameData.score >= 15000:
		stage = floori(15000 / 3000.0)
	
	var hp_scale := 15
	var speed_scale := 4
	var score_scale := 25
	
	match type:
		Enemy.Types.SKELETON:
			hp_scale = 20
			speed_scale = 1
		Enemy.Types.BIRD:
			hp_scale = 10
			speed_scale = 10
	
	return {
		"hp": base_hp + stage * hp_scale,
		"speed": mini(base_speed + stage * speed_scale, 200),
		"score": base_score + stage * score_scale,
	}

func _create_timer(timer_name: String, interval: float, action: Callable) -> void:
	var timer := Timer.new()
	timer.wait_time = interval
	timer.autostart = true
	timer.timeout.connect(action)
	add_child(timer)
	timers[timer_name] = timer

func _in_battle() -> bool:
	return GameData.current_game_state == GameData.GameState.BATTLE

func _spawn_skeleton(no_reward: bool = false) -> void:
	if not _in_battle():
		return

	var skeleton := skeleton_scene.instantiate()	
	var stats := _get_enemy_stats(skeleton.type, 100, 60, 100)
	var y_pos := randf_range(-30, 10)
	var rand_scale := randf_range(2.0, 5.0)
	
	if no_reward:
		stats.score = 0
		
	skeleton.setup(Vector2(0, y_pos), rand_scale, stats.hp, stats.speed, stats.score)
	spawner_1.add_child(skeleton)

func _spawn_bird() -> void:
	if not _in_battle():
		return

	var bird := bird_scene.instantiate()
	var stats := _get_enemy_stats(bird.type, 50, 100, 150)
	var rand_position := Vector2(0, randf_range(-30, 30))

	var margin := 32
	var viewport_edge := get_viewport_rect().size.x - margin
	var y_pos = spawner_2.global_position.y + rand_position.y

	var warning := Sprite2D.new()
	warning.texture = bird_warning
	warning.global_position = Vector2(viewport_edge, y_pos)
	add_child(warning)

	await get_tree().create_timer(1.0).timeout

	warning.queue_free()
	bird.setup(rand_position, 1.0, stats.hp, stats.speed, stats.score)
	spawner_2.add_child(bird)

func _spawn_horizontal_coins(amount: int = randi_range(1, 5)) -> void:
	if not _in_battle():
		return
	var offset := Vector2(0.0, randf_range(-30, 30))
	for i in amount:
		var coin := coin_scene.instantiate()
		coin.setup(offset)
		spawner_2.add_child(coin)
		offset.x += 32.0

func _spawn_coin_wave() -> void:
	_spawn_horizontal_coins(randi_range(5, 10))

func _spawn_cat() -> void:
	if not _in_battle():
		return
	var cat := cat_scene.instantiate() as Cat
	var stage := floori(GameData.score / 1000.0)
	var spawn_chance := minf(0.5 + stage * 0.05, 0.9)
	if spawn_chance < randf():
		return
	cat.position.y = randf_range(-30, 30)
	cat.slashed.connect(_punish_100_skeletons)
	spawner_1.add_child(cat)

func _punish_100_skeletons() -> void:
	await get_tree().create_timer(5.0).timeout
	if not _in_battle():
		return
		
	for i in 100:
		_spawn_skeleton(true)
		await get_tree().create_timer(0.1).timeout
