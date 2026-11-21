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
	await ticks(2)
	Input.action_release("dash")
	check(a.position.x < launch.x and not a.charged, "dash starts with a short physical backstep")
	await ticks(8)
	check(a.position.x > launch.x + 16 and a.get_node("Trail").marks.size() >= 2, "forward burst leaves spaced afterimages")
	await ticks(6)
	await tap("dash")
	check(not a.charged and a.dash_time <= 0 and a.windup_left <= 0 and b.charged, "second dash rejected before landing; B keeps own charge")
	await ticks(45)
	check(a.is_on_floor() and a.charged and a.get_node("Trail").marks.is_empty(), "landing recharges and trail fades")
	await walk(528)
	await tap("interact")
	check(level.active.get_node("HUD/Reader").visible, "interact still opens note")
	await tap("interact")
	await walk(754)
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
	var saw_slide := false
	var old_view_held := true
	for i in 18:
		var before: Vector2 = a.global_position
		await ticks(1)
		var dx: float = a.global_position.x - before.x
		continuous = continuous and dx > 0 and dx < 5 and absf(a.global_position.y-before.y) < 1
		var center := cam.get_screen_center_position().x
		if level.active.name == &"Atrium":
			old_view_held = old_view_held and absf(center - edge_center) < 1
		elif center > edge_center + 10 and center < 768 + half_width - 10:
			saw_slide = true
	Input.action_release("right")
	check(continuous and level.active.name == &"Counterweight", "held movement crosses seam without teleport or pause")
	check(crossings.size() == 1 and crossings[0][0] == a and crossings[0][3] < 768, "front edge signals entry once before center crosses")
	check(old_view_held and saw_slide, "neighbour revealed by camera pan only after crossing")
	await walk(739)
	check(level.active.name == &"Atrium", "walk back across same seam")
	check(crossings.size() == 2 and crossings[1][2] == &"Atrium" and crossings[1][3] > 768, "left edge immediately signals return")
	await ticks(20)
	check(absf(cam.get_screen_center_position().x - edge_center) < 1, "reverse pan settles back inside atrium")
	await walk(1070)
	check(b.global_position == b_start and level.residents[b].name == &"Atrium", "B stays in original room")
	await walk(1110)
	check(a.global_position.x < 1110, "surface gate blocks A")
	await tap("turn")
	check(level.active.name == &"Atrium" and level.active.b.controlled, "control and camera return to B")
	await walk(1024)
	check(level.active.name == &"Counterweight" and level.active.flag_on(&"weight"), "B walks across and pushes box onto plate")
	await walk(975)
	await tap("turn")
	await walk(1216)
	await tap("interact")
	check(level.active.flag_on(&"seal"), "A takes seal beyond gate")
	await walk(1424)
	await ticks(44)
	check(level.active.name == &"Gallery" and a.is_on_floor(), "drop through lower shared edge")
	check(absf(cam.get_screen_center_position().y - 576) < 1 and level.view.visible_bounds.size.y == 384, "shallow room vertically centered and masked at native scale")
	check(level.get_node("Counterweight").flag_on(&"weight"), "vacated room keeps box on plate")
	await walk(1220)
	Input.action_press("left")
	await tap("jump")
	await ticks(31)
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
	await tap("jump")
	await ticks(50)
	check(a.is_on_floor() and absf(a.global_position.y - 462) < 1, "jump through underside and land on top")
	await tap("jump")
	await ticks(8)
	await walk(276)
	await ticks(42)
	await tap("jump")
	await ticks(8)
	await walk(224)
	await ticks(45)
	check(level.active.name == &"Atrium" and a.is_on_floor(), "climb back into upper room")
	await walk(368)
	await ticks(45)
	await walk(64)
	check(level.active.name == &"Terminal", "west shaft returns to terminal")
	check(absf(cam.get_screen_center_position().x - 384) < 1 and level.view.visible_bounds.size.x == 768, "narrow room horizontally centered and masked at native scale")
	check(constant_zoom, "fixed 1x zoom on every sampled frame including room pans")
	await tap("interact")
	check(level.completed, "finish connected circuit")
	await tap("reset_level")
	await ticks(10)
	check(current_scene.active.name == &"Atrium" and not current_scene.active.flag_on(&"seal"), "restart whole layout")
	quit(1 if errors else 0)
