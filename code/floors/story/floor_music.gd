extends AudioStreamPlayer

const FloorScore = preload("res://floors/story/floor_score.gd")
@export var tracks: Array[AudioStream] = []
@export var score: FloorScore
var bag: Array[AudioStream] = []
var wait_seconds := 0.0

func _ready() -> void:
	if score:
		tracks = score.tracks
	process_mode = Node.PROCESS_MODE_ALWAYS
	volume_db = -18
	wait_seconds = randf_range(9, 24)
	finished.connect(func(): wait_seconds = randf_range(75, 180))

func _process(delta: float) -> void:
	# The camera and the respawn blackout suspend physics while the score continues.
	var hold: bool = (get_tree().paused and get_parent().room_pause_left <= 0.0
		and not get_node("/root/RespawnFade").resume_on_reveal)
	if stream_paused != hold:
		stream_paused = hold
	if hold or playing or tracks.is_empty():
		return
	wait_seconds -= delta
	if wait_seconds <= 0:
		if bag.is_empty():
			bag.assign(tracks)
			bag.shuffle()
			if bag.size() > 1 and bag.back() == stream:
				bag.reverse()
		stream = bag.pop_back()
		play()

