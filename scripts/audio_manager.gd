extends Node

func play_sfx(stream: AudioStream) -> void:
	var sfx = AudioStreamPlayer.new()
	sfx.stream = stream
	sfx.finished.connect(sfx.queue_free)
	add_child(sfx)
	sfx.play()
