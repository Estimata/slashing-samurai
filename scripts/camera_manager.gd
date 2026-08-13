extends Node2D

enum CameraMode { 
	FOLLOW, 
	FIXED 
}

@onready var player := %Player
@onready var camera := %Camera2D
@onready var sub_camera := %SubCamera2D

var current_camera_mode = CameraMode.FIXED
var camera_target

func _ready() -> void:
	GameData.game_state_changed.connect(_on_game_state_changed)
	_reset_camera()
	camera_target = player

func _process(_delta: float) -> void:
	if current_camera_mode == CameraMode.FOLLOW:
		_move_camera(camera_target.global_position)

func _move_camera(target_position: Vector2):
	camera.global_position = target_position
	sub_camera.global_position = target_position

func _reset_camera():
	var center = get_viewport_rect().size / 2
	camera.global_position = center
	sub_camera.global_position = center
	camera.reset_smoothing()
	sub_camera.reset_smoothing()

func _on_game_state_changed(state):
	match state:
		GameData.GameState.ROAM:
			current_camera_mode = CameraMode.FOLLOW
		GameData.GameState.IDLE:
			current_camera_mode = CameraMode.FIXED
			_reset_camera()
			
