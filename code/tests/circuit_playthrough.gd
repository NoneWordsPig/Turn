extends SceneTree

var errors := 0

func _initialize() -> void:
	run.call_deferred()

func ticks(n: int) -> void:
	for i in n:
		await physics_frame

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
	await walk(635)
	await tap("interact")
	check(level.active.get_node("HUD/Reader").visible, "interact still opens note")
	await tap("interact")
	await walk(1010)
	var cam: Camera2D = root.get_camera_2d()
	var half_width := root.get_visible_rect().size.x / (2.0 * cam.zoom.x)
	var edge_center := cam.get_screen_center_position().x
	check(cam == level.view and absf(edge_center + half_width - 1024.0) < 1 and a.global_position.x - edge_center > half_width * 0.85, "camera holds inside atrium while A reaches screen edge")
	var b_start: Vector2 = b.global_position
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
		elif center > edge_center + 10 and center < 1024 + half_width - 10:
			saw_slide = true
	Input.action_release("right")
	check(continuous and level.active.name == &"Counterweight", "held movement crosses seam without teleport or pause")
	check(old_view_held and saw_slide, "neighbour revealed by camera pan only after crossing")
	await walk(995)
	check(level.active.name == &"Atrium", "walk back across same seam")
	await ticks(20)
	check(absf(cam.get_screen_center_position().x - edge_center) < 1, "reverse pan settles back inside atrium")
	await walk(1540)
	check(b.global_position == b_start and level.residents[b].name == &"Atrium", "B stays in original room")
	await walk(1566)
	check(a.global_position.x < 1567, "surface gate blocks A")
	await tap("turn")
	check(level.active.name == &"Atrium" and level.active.b.controlled, "control and camera return to B")
	await walk(1455)
	check(level.active.name == &"Counterweight" and level.active.flag_on(&"weight"), "B walks across and pushes box onto plate")
	await walk(1360)
	await tap("turn")
	await walk(1729)
	await tap("interact")
	check(level.active.flag_on(&"seal"), "A takes seal beyond gate")
	await walk(2000)
	await ticks(44)
	check(level.active.name == &"Gallery" and a.is_on_floor(), "drop through lower shared edge")
	var half_height := root.get_visible_rect().size.y / (2.0 * cam.zoom.y)
	check(cam.get_screen_center_position().y - half_height >= 351.9, "camera settles inside shallow lower room")
	check(level.get_node("Counterweight").flag_on(&"weight"), "vacated room keeps box on plate")
	await tap("reset")
	await ticks(8)
	check(level.active.name == &"Gallery" and level.active.flag_on(&"seal") and level.residents[b].name == &"Counterweight", "R resets only occupied room")
	# Approach left shaft from below, jump onto the step, then out onto the upper floor.
	await walk(443)
	await tap("jump")
	await ticks(9)
	await walk(399)
	await ticks(42)
	check(a.global_position.y < 380, "lower shaft step reachable")
	await tap("jump")
	await ticks(8)
	await walk(352)
	await ticks(45)
	check(level.active.name == &"Atrium" and a.is_on_floor(), "climb back into upper room")
	await walk(-470)
	check(level.active.name == &"Terminal", "left edge leads directly to terminal")
	await tap("interact")
	check(level.completed, "finish connected circuit")
	await tap("reset_level")
	await ticks(10)
	check(current_scene.active.name == &"Atrium" and not current_scene.active.flag_on(&"seal"), "restart whole layout")
	quit(1 if errors else 0)
