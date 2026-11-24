extends SceneTree

var errors := 0
var constant_zoom := true

func _initialize() -> void:
	run.call_deferred()

func ticks(n: int) -> void:
	for i in n:
		await physics_frame
		var cam := root.get_camera_2d()
		if cam and cam.is_current():
			constant_zoom = constant_zoom and cam.zoom.is_equal_approx(Vector2.ONE)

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
	check(reader.visible and reader.get_node("CloseHint").text.contains("[X]"), "physical X opens note and reader advertises X")
	await interact_with_x()
	check(not reader.visible, "physical X closes note")
	# Leave braking distance before the leading edge reaches the seam.
	await walk(746)
	var cam: Camera2D = root.get_camera_2d()
	var half_width: float = level.active.bounds.size.x * 0.5
	var edge_center := cam.get_screen_center_position().x
	check(cam == level.view and absf(edge_center + half_width - 768.0) < 1 and a.global_position.x - edge_center > half_width * 0.85, "camera holds inside atrium while A reaches screen edge")
	var b_start: Vector2 = b.global_position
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
	check(still_during_pause and absi(paused_frames - roundi(level.room_pause_seconds * Engine.physics_ticks_per_second)) <= 1, "room transition holds player physics and hazard time for the configured interval")
	check(continuous and resumed and level.active.name == &"Counterweight", "held movement resumes after the camera settles")
	check(crossings.size() == 1 and crossings[0][0] == a and crossings[0][3] < 768, "front edge signals entry once before center crosses")
	check(old_view_held and saw_slide, "neighbour revealed by camera pan only after crossing")
	await walk(800)
	await walk(739)
	check(level.active.name == &"Atrium", "walk back across same seam")
	check(crossings.size() == 2 and crossings[1][2] == &"Atrium" and crossings[1][3] > 768, "left edge immediately signals return")
	await ticks(24)
	check(absf(cam.get_screen_center_position().x - edge_center) < 1, "reverse pan settles back inside atrium")
	await walk(1070)
	check(b.global_position == b_start and level.residents[b].name == &"Atrium", "B stays in original room")
	await walk(1110)
	check(a.global_position.x < 1110, "surface gate blocks A")
	Input.action_press("crouch")
	Input.action_press("right")
	await ticks(48)
	check(a.figure_row in [a.Motion.CROUCH_IDLE, a.Motion.CROUCH_WALK] and is_equal_approx(a.get_node("Figure").scale.y, 1.1), "crouch uses authored frames with a stationary foot anchor")
	Input.action_release("right")
	Input.action_release("crouch")
	check(a.global_position.x < 1110, "crouching cannot bypass unpowered gate")
	await tap("turn")
	check(level.active.name == &"Atrium" and level.active.b.controlled, "control and camera return to B")
	await walk(986)
	Input.action_press("right")
	await ticks(7)
	var push_frames := {}
	var steady_contact := true
	var reached_loop := false
	var ballast = level.get_node("Counterweight/Inner/Ballast")
	var spacing: float = ballast.global_position.x - b.global_position.x
	for tick in 12:
		await ticks(1)
		steady_contact = steady_contact and absf((ballast.global_position.x - b.global_position.x) - spacing) < 0.35
		if b.figure_row == b.Motion.PUSH_LOOP:
			reached_loop = true
			push_frames[b.get_node("Figure").frame] = true
		else:
			steady_contact = steady_contact and not reached_loop and b.figure_row == b.Motion.PUSH_IN
	Input.action_release("right")
	check(steady_contact and push_frames.size() >= 2, "continuous push keeps contact and advances the push loop")
	await walk(1024)
	check(level.active.name == &"Counterweight" and level.active.flag_on(&"weight"), "B walks across and pushes box onto plate")
	await walk(975)
	await interact_with_x()
	check(not level.active.flag_on(&"calibrated"), "prism requires the surface seal")
	await tap("turn")
	await walk(1216)
	await interact_with_x()
	check(level.active.flag_on(&"seal"), "A takes seal beyond gate")
	check(not level.get_node("Terminal").flag_on(&"ready"), "seal alone cannot unlock the terminal")
	await tap("turn")
	await interact_with_x()
	check(level.active.flag_on(&"calibrated"), "authorized inner prism lights the paired detector")
	await interact_with_x()
	check(not level.get_node("Terminal").flag_on(&"ready"), "breaking the inner light path closes the surface interlock again")
	await interact_with_x()
	await tap("turn")
	await walk(1424)
	await ticks(44)
	check(level.active.name == &"Gallery" and a.is_on_floor(), "drop through lower shared edge")
	check(absf(cam.get_screen_center_position().y - 576) < 1 and level.view.visible_bounds.size.y == 384, "shallow room vertically centered and masked at native scale")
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
	check(level.active.name == &"Gallery" and level.active.flag_on(&"seal") and level.residents[b].name == &"Counterweight", "R resets only occupied room")
	# Approach left shaft from below, jump onto the step, then out onto the upper floor.
	await walk(724)
	check(level.active.name == &"Terminal", "lower rooms share a walkable seam")
	await walk(336)
	check(a.global_position.y > 510, "stand directly below one-way platform")
	Input.action_press("jump")
	await ticks(25)
	Input.action_release("jump")
	await ticks(29)
	check(a.is_on_floor() and absf(a.global_position.y + a.standing_size.y / 2.0 - 512) < 1, "jump through underside and land on top")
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
	await walk(235)
	await ticks(45)
	check(a.is_on_floor() and absf(a.global_position.y + a.standing_size.y / 2.0 - 384) < 1, "third landing rests at the room seam")
	Input.action_press("jump")
	await ticks(5)
	await walk(164)
	Input.action_release("jump")
	await ticks(45)
	check(level.active.name == &"Atrium" and a.is_on_floor(), "climb back into upper room")
	await walk(368)
	await ticks(45)
	await walk(64)
	check(level.active.name == &"Terminal", "west shaft returns to terminal")
	check(absf(cam.get_screen_center_position().x - 384) < 1 and level.view.visible_bounds.size.x == 768, "narrow room horizontally centered and masked at native scale")
	check(constant_zoom, "fixed 1x zoom on every sampled frame including room pans")
	await interact_with_x()
	check(level.completed, "finish connected circuit")
	check(level.active.get_node("Surface/Checklist/Label").text == "2 / 2", "terminal confirms both inputs")
	await interact_with_x()
	await ticks(5)
	check(current_scene.scene_file_path == "res://floors/01_living/Living.tscn", "completed reference opens the campaign via Next Floor")
	change_scene_to_file("res://scenes/levels/RelayCircuit.tscn")
	await ticks(10)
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
	check(wall_is_stable and absf(wall_stop.x - a.standing_size.x / 2.0) < 1 and current_scene.active.name == &"Atrium", "layout exterior wall stops held movement without jitter or room change")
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
