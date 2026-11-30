extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var tracks := {}
	for zone: String in ["living", "lab", "storage", "return_lab"]:
		change_scene_to_file("res://floors/story/" + zone + "/Chapter.tscn")
		await scene_changed
		var music = current_scene.get_node("Music")
		assert(music.tracks.size() == 3 and not music.playing and music.wait_seconds >= 9)
		var recent: AudioStream
		for i in 6:
			music._process(music.wait_seconds + 1)
			assert(music.playing and music.stream != recent and not music.stream.loop)
			assert(music.stream.get_length() > 1.0 and music.stream.resource_path.contains("/" + zone + "/"))
			if i < 3:
				assert(not tracks.has(music.stream.resource_path))
				tracks[music.stream.resource_path] = true
			recent = music.stream
			paused = true
			music._process(0.1)
			assert(music.stream_paused)
			current_scene.room_pause_left = 0.2
			music._process(0.1)
			assert(not music.stream_paused)
			current_scene.room_pause_left = 0
			paused = false
			music.stop()
			music.finished.emit()
			assert(music.wait_seconds >= 75 and music.wait_seconds <= 180)
			music._process(1)
			assert(not music.playing)
		print("PASS intermittent playlist ", zone)
	assert(tracks.size() == 12)
	quit()
