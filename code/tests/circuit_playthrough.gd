extends SceneTree

var errors := 0
var uniform_zoom := true

func _initialize() -> void:
	run.call_deferred()

func ticks(n: int) -> void:
	for i in n:
		await physics_frame
		var cam := root.get_camera_2d()
		if cam and cam.is_current():
			uniform_zoom = uniform_zoom and is_equal_approx(cam.zoom.x, cam.zoom.y) and cam.zoom.x >= 1.0

func tap(action: String) -> void:
	Input.action_press(action)
	await ticks(2)
	Input.action_release(action)
	await ticks(2)

func interact_with_x() -> void:
	var key := InputEventKey.new()
	key.physical_keycode = KEY_X
	key.pressed = true
	Input.parse_input_event(key)
	await ticks(2)
	var release := key.duplicate() as InputEventKey
	release.pressed = false
	Input.parse_input_event(release)
	await ticks(2)

func check(value: bool, label: String) -> void:
	if value:
		print("PASS ", label)
	else:
		errors += 1
		push_error(label)

func walk(x: float) -> void:
	var actor = current_scene.a if current_scene.side == 1 else current_scene.b
	var direction := signf(x - actor.global_position.x)
	var action := "right" if direction > 0 else "left"
	Input.action_press(action)
	for i in 480:
		if direction * (x - actor.global_position.x) <= 2:
			break
		await ticks(1)
	Input.action_release(action)
	await ticks(2)

func run() -> void:
	change_scene_to_file("res://scenes/levels/RelayCircuit.tscn")
	await ticks(16)
	var level = current_scene
	var a = level.a
	var b = level.b
	check(get_nodes_in_group("room_actors").size() == 2, "only two live actors")
	await tap("jump")
	await ticks(5)
	var launch: Vector2 = a.position
	Input.action_press("dash")
	var immediate := false
	for i in 2:
		var before_dash: Vector2 = a.position
		await ticks(1)
		if not a.charged:
			immediate = a.position.x > before_dash.x and is_equal_approx(a.position.y, before_dash.y)
			break
	Input.action_release("dash")
	check(immediate, "first accepted dash tick moves forward")
	check(not level.view.offset.is_zero_approx() and level.view.offset.length() <= a.dash_shake_pixels, "active room camera starts a bounded shake")
	await ticks(8)
	check(a.position.x > launch.x + 16 and a.get_node("Trail").marks.size() >= 2, "forward burst leaves spaced afterimages")
	await ticks(6)
	check(level.view.offset.is_zero_approx(), "room camera shake settles at its original offset")
	await tap("dash")
	check(not a.charged and a.dash_time <= 0 and b.charged and level.view.offset.is_zero_approx(), "rejected dash leaves camera still and B charged")
	await ticks(45)
	check(a.is_on_floor() and a.charged and a.get_node("Trail").marks.is_empty(), "landing recharges and trail fades")
	await walk(528)
	await interact_with_x()
	var reader: Control = level.active.get_node("HUD/Reader")
	check(reader.visible and reader.get_node("Text").text.contains("[X]"), "physical X opens note and reader advertises X")
	await interact_with_x()
	check(not reader.visible, "physical X closes note")
	# Leave braking distance before the leading edge reaches the seam.
	await walk(746)
	var cam: Camera2D = root.get_camera_2d()
	var half_width: float = level.active.bounds.size.x * 0.5
	var edge_center := cam.get_screen_center_position().x
	check(cam == level.view and absf(edge_center + half_width - 768.0) < 1 and a.global_position.x - edge_center > half_width * 0.85, "camera holds inside atrium while A reaches screen edge")
	var crossings := []
	level.room_entered.connect(func(actor, previous, destination):
		crossings.append([actor, previous.name, destination.name, actor.global_position.x]))
	Input.action_press("right")
	var continuous := true
	var still_during_pause := true
	var paused_frames := 0
	var hazard = level.get_node("Gallery/Surface/Teeth")
	var resumed := false
	var saw_slide := false
	var old_view_held := true
	for i in 60:
		var before: Vector2 = a.global_position
		var velocity_before: Vector2 = a.velocity
		var hazard_time_before: float = hazard.elapsed
		await ticks(1)
		var dx: float = a.global_position.x - before.x
		var center := cam.get_screen_center_position().x
		if paused:
			paused_frames += 1
			still_during_pause = still_during_pause and a.global_position.is_equal_approx(before) and a.velocity.is_equal_approx(velocity_before)
			still_during_pause = still_during_pause and hazard.elapsed == hazard_time_before
		else:
			continuous = continuous and dx > 0 and dx < 5 and absf(a.global_position.y-before.y) < 1
		if level.active.name == &"Atrium":
			old_view_held = old_view_held and absf(center - edge_center) < 1
		elif center > edge_center + 10 and center < 768 + half_width - 10:
			saw_slide = true
		if paused_frames > 0 and not paused:
			resumed = dx > 0 and absf(center - 768 - half_width) < 1
			break
	Input.action_release("right")
	check(still_during_pause and paused_frames >= 19 and paused_frames <= 22, "room transition holds player physics and hazard time for about 0.34 seconds")
	check(continuous and resumed and level.active.name == &"Counterweight", "held movement resumes after the camera settles")
	check(crossings.size() == 1 and crossings[0][0] == a and crossings[0][3] < 768, "front edge signals entry once before center crosses")
	check(old_view_held and saw_slide, "neighbour revealed by camera pan only after crossing")
	await walk(800)
	await tap("turn")
	await walk(875)
	check(b.global_position.x < 881, "B can move away from its spawn within the room")
	await tap("turn")
	await walk(739)
	check(level.active.name == &"Atrium", "walk back across same seam")
	check(b.awaiting_control and b.global_position == level.active.get_node("Entries/Start/B").global_position, "returning to an old room parks B at its default spawn")
	check(crossings.size() == 2 and crossings[1][2] == &"Atrium" and crossings[1][3] > 768, "left edge immediately signals return")
	await ticks(24)
	check(absf(cam.get_screen_center_position().x - edge_center) < 1, "reverse pan settles back inside atrium")
	await walk(1070)
	var spirit_start: Vector2 = level.active.get_node("Entries/Start/B").global_position
	check(b.global_position == spirit_start and level.residents[b] == level.active and b.awaiting_control, "B follows A and waits at the new room's default spawn")
	await walk(1110)
	check(a.global_position.x < 1110, "surface gate blocks A")
	await tap("turn")
	check(level.active.name == &"Counterweight" and b.controlled and not b.awaiting_control and absf(b.global_position.x - spirit_start.x) < 0.1 and absf(b.global_position.y - spirit_start.y) < 3.0, "first Tab takes control of B at the new room's spawn")
	await walk(1024)
	check(level.active.name == &"Counterweight" and level.active.flag_on(&"weight"), "B pushes the room's box onto the plate")
	await walk(975)
	await tap("turn")
	await walk(1216)
	await interact_with_x()
	check(level.active.flag_on(&"seal"), "A takes seal beyond gate")
	await walk(1424)
	await ticks(44)
	check(level.active.name == &"Gallery" and a.is_on_floor(), "drop through lower shared edge")
	check(absf(cam.get_screen_center_position().y - 576) < 1 and level.view.visible_bounds.size.y == 384, "shallow room vertically centered and masked")
	check(level.get_node("Counterweight").flag_on(&"weight"), "vacated room keeps box on plate")
	await walk(1220)
	Input.action_press("left")
	Input.action_press("jump")
	await ticks(35)
	Input.action_release("jump")
	Input.action_release("left")
	await ticks(18)
	check(a.global_position.x < 1120 and a.global_position.x > 1040 and a.is_on_floor(), "cross gallery spikes on foot")
	await tap("reset")
	await ticks(8)
	var reset_spirit: Vector2 = level.active.get_node("Entries/Start/B").global_position
	check(level.active.name == &"Gallery" and level.active.flag_on(&"seal") and b.global_position == reset_spirit and b.awaiting_control, "R resets both actors and preserves the level seal")
	# Approach left shaft from below, jump onto the step, then out onto the upper floor.
	await walk(724)
	check(level.active.name == &"Terminal", "lower rooms share a walkable seam")
	await walk(336)
	check(a.global_position.y > 510, "stand directly below one-way platform")
	Input.action_press("jump")
	await ticks(25)
	Input.action_release("jump")
	await ticks(29)
	check(a.is_on_floor() and absf(a.global_position.y - 462) < 1, "jump through underside and land on top")
	Input.action_press("jump")
	await ticks(12)
	await walk(276)
	Input.action_release("jump")
	await ticks(42)
	Input.action_press("jump")
	for i in 12:
		await ticks(1)
		if paused:
			break
	var ascent_at_seam: float = a.velocity.y
	var height_at_seam: float = a.global_position.y
	check(paused and level.active.name == &"Atrium" and ascent_at_seam < -a.jump_speed * a.jump_release_ratio, "upward room pause starts while jump release would still cut ascent")
	await ticks(13)
	Input.action_release("jump")
	check(paused and is_equal_approx(a.global_position.y, height_at_seam), "holding Z through the transition keeps the actor stationary")
	for i in 24:
		await ticks(1)
		if not paused:
			break
	var expected_ascent: float = ascent_at_seam + a.gravity / Engine.physics_ticks_per_second
	check(not paused and is_equal_approx(a.velocity.y, expected_ascent), "releasing after holding Z during an upward pause preserves ascent")
	await walk(224)
	await ticks(45)
	check(level.active.name == &"Atrium" and a.is_on_floor(), "climb back into upper room")
	await walk(368)
	await ticks(45)
	await walk(64)
	check(level.active.name == &"Terminal", "west shaft returns to terminal")
	check(absf(cam.get_screen_center_position().x - 384) < 1 and level.view.visible_bounds.size.x == 768, "narrow room horizontally centered and masked")
	check(cam.zoom.x > 1.0 and uniform_zoom, "compact rooms scale uniformly to the viewport, including room pans")
	await interact_with_x()
	check(level.completed, "finish connected circuit")
	await tap("reset_level")
	await ticks(10)
	check(current_scene.active.name == &"Atrium" and not current_scene.active.flag_on(&"seal"), "restart whole layout")
	a = current_scene.a
	a.global_position = Vector2(32, 330)
	a.reset_motion()
	await ticks(10)
	Input.action_press("left")
	await ticks(24)
	var wall_stop: Vector2 = a.global_position
	var wall_is_stable := true
	for frame in 12:
		await ticks(1)
		wall_is_stable = wall_is_stable and a.global_position.is_equal_approx(wall_stop) and a.is_on_wall()
	Input.action_release("left")
	check(wall_is_stable and absf(wall_stop.x - 12) < 1 and current_scene.active.name == &"Atrium", "layout exterior wall stops held movement without jitter or room change")
	a.global_position.x = 751
	a.reset_motion()
	Input.action_press("right")
	for i in 16:
		await ticks(1)
		if paused:
			break
	check(paused, "crossing starts another pause after restarting")
	await tap("jump")
	check(paused and is_zero_approx(a.velocity.y), "jump tap does not move the actor during the pause")
	for i in 30:
		await ticks(1)
		if not paused:
			break
	Input.action_release("right")
	check(not paused and a.velocity.y < 0.0, "jump tapped during the pause is applied on resume")
	Input.action_press("left")
	for i in 16:
		await ticks(1)
		if paused:
			break
	Input.action_release("left")
	check(paused, "reverse crossing can pause while airborne")
	await tap("reset_level")
	check(not paused and current_scene.active.name == &"Atrium", "reset during a transition clears the pause")
	quit(1 if errors else 0)
