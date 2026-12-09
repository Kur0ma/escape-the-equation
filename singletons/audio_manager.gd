extends Node

func play_sfx(stream: AudioStream, pitch_variance: float = 0.05) -> void:
	if stream == null:
		return
	
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.bus = "SFX"
	player.pitch_scale = randf_range(1.0 - pitch_variance, 1.0 + pitch_variance)
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()
