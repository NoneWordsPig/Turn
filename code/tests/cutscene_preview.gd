extends SceneTree

var errors := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	if ok:
		print("PASS ", label)
	else:
		errors += 1
		push_error(label)

func tap(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	root.push_input(event, true)
	event.pressed = false
	root.push_input(event, true)

func skip() -> void:
	var event := InputEventAction.new()
	event.action = "skip_cutscene"
	event.pressed = true
	root.push_input(event, true)
	event.pressed = false
	root.push_input(event, true)

func run() -> void:
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await scene_changed
	var preview = current_scene
	var film := preview.get_node("Frame/Film") as VideoStreamPlayer
	check(preview.reel_index == 0 and film.is_playing(), "F5 starts the first film")
	skip()
	check(preview.reel_index == 0, "first 0.6 seconds protected")
	tap(KEY_SPACE)
	var expected := ["late_hand", "identity", "three_am"]
	var sizes := [3, 3, 4]
	var total_ms := 0
	check(preview.reels.size() == 3, "only cross-floor films are active")
	for i in expected.size():
		var reel: Dictionary = preview.reels[i]
		total_ms += int(reel.duration_ms)
		check(reel.shots.size() == sizes[i], "shot count for " + expected[i])
		for j in sizes[i]:
			preview.seek_to(i, j)
			await process_frame
			check(film.stream is VideoStreamTheora and film.stream.resource_path.ends_with("/" + expected[i] + ".ogv"), "correct movie resource")
			check(film.paused and preview.shot_index() == j and absf(film.stream_position * 1000.0 - float(reel.shots[j].start_ms)) < 5.0, "paused seek to " + str(reel.shots[j].name))
	check(total_ms == 50000, "50 second playlist")
	tap(KEY_RIGHT)
	check(preview.reel_index == 0 and preview.shot_index() == 0, "step wraps to first shot")
	tap(KEY_LEFT)
	check(preview.reel_index == 2 and preview.shot_index() == 3, "step back wraps to last shot")
	tap(KEY_SPACE)
	film.stream_position = float(preview.reels[2].duration_ms) / 1000.0 - 0.5
	var deadline := Time.get_ticks_msec() + 4000
	while preview.reel_index == 2 and Time.get_ticks_msec() < deadline:
		await process_frame
	check(preview.reel_index == 0 and film.is_playing(), "last film finishes and loops automatically")
	preview.seek_to(0, 1)
	skip()
	check(preview.reel_index == 1 and film.is_playing(), "skip starts next film")
	tap(KEY_ESCAPE)
	await scene_changed
	check(current_scene.scene_file_path == "res://main_menu/MainMenu.tscn", "Esc returns to title")
	quit(1 if errors else 0)
