extends Node

@export var bgm_pool: Array[AudioStream]
@export var fade_time := 2.0
@export var target_bgm_db := -2.5

@onready var audio_player_a := $AudioStreamerA
@onready var audio_player_b := $AudioStreamerB

var playlist: Array[AudioStream] = []
var index := 0

var current: AudioStreamPlayer
var next: AudioStreamPlayer

var fading := false
var fade_elapsed := 0.0

func _ready():
	randomize()
	reshuffle()

	current = audio_player_a
	next = audio_player_b

	play_next()

func reshuffle():
	playlist = bgm_pool.duplicate()
	playlist.shuffle()
	index = 0

func _process(delta):
	if current.stream and not fading:
		var remaining = current.stream.get_length() - current.get_playback_position()
		if remaining <= fade_time:
			play_next()

	if fading:
		fade_elapsed += delta
		var t = clampf(fade_elapsed / fade_time, 0.0, 1.0)

		current.volume_db = lerpf(target_bgm_db, -40.0, t)
		next.volume_db    = lerpf(-40.0, target_bgm_db, t)

		if t >= 1.0:
			current.stop()
			var temp = current
			current = next
			next = temp
			current.volume_db = target_bgm_db
			fading = false
			fade_elapsed = 0.0

func play_next():
	if fading:
		return  # ← guard
	if index >= playlist.size():
		reshuffle()
	next.stream = playlist[index]
	index += 1
	next.volume_db = -40.0
	next.play()
	fading = true
	fade_elapsed = 0.0
