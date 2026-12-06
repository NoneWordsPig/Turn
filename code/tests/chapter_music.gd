extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var course := {
		"living": "res://floors/01_living/Living.tscn",
		"lab": "res://floors/02_lab/Lab.tscn",
		"storage": "res://floors/03_storage/Storage.tscn",
		"return_lab": "res://floors/04_lab_return/LabReturn.tscn",
	}
	var story := {}
	for zone: String in course:
		story[zone] = "res://floors/story/" + zone + "/Chapter.tscn"
	await verify_floors(course)
	await verify_floors(story)
	quit()

func verify_floors(paths: Dictionary) -> void:
	var tracks := {}
	for zone: String in paths:
		change_scene_to_file(paths[zone])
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
			if i == 0:
				var fade = root.get_node("RespawnFade")
				fade.play(func(): pass)
				var saw_black := false
				for frame in 85:
					await process_frame
					if paused and fade.get_node("Black").color.a > 0.99:
						saw_black = true
					assert(music.playing and not music.stream_paused and music.stream == recent)
				assert(saw_black and not paused)
			music.stop()
			music.finished.emit()
			assert(music.wait_seconds >= 75 and music.wait_seconds <= 180)
			music._process(1)
			assert(not music.playing)
		print("PASS intermittent playlist ", paths[zone])
	assert(tracks.size() == 12)
