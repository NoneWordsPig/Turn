extends SceneTree

var failures := 0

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

func set_key(keycode: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.physical_keycode = keycode
	event.pressed = pressed
	Input.parse_input_event(event)

func check(ok: bool, description: String) -> void:
	if not ok:
		push_error(description)
		failures += 1
	else:
		print("PASS ", description)

func walk(actor: Node2D, x: float) -> void:
	var direction := signf(x - actor.position.x)
	var action := "right" if direction > 0 else "left"
	Input.action_press(action)
	for i in 280:
		if direction * (x - actor.position.x) <= 2:
			break
		await ticks(1)
	Input.action_release(action)
	await ticks(5)

func run() -> void:
	change_scene_to_file("res://scenes/story/quarters/Quarters.tscn")
	await ticks(10)
	var quarters = current_scene
	var body = quarters.get_node("Body")
	await walk(body, 157)
	await tap("interact")
	var paper: Control = quarters.get_node("HUD/Reader")
	check(paper.visible and body.finished and paper.size == root.get_visible_rect().size, "report dims the complete viewport")
	var scroll: VScrollBar = paper.get_node("Text").get_v_scroll_bar()
	set_key(KEY_DOWN, true)
	await ticks(2)
	set_key(KEY_DOWN, false)
	await ticks(2)
	check(scroll.value > 0 and paper.get_node("CloseHint").visible, "long report scrolls with the close hint always visible")
	await tap("interact")
	set_key(KEY_W, true)
	await ticks(6)
	set_key(KEY_W, false)
	check(not quarters.climbing and body.is_on_floor(), "climb input away from the ladder has no effect")
	var ladder: Node2D = quarters.get_node("Surface/Ladder")
	await walk(body, ladder.position.x)
	check(quarters.witnessed == 3, "latch, drawer and cart move before the ladder")
	await tap("interact")
	check(current_scene == quarters and not quarters.climbing, "interact at the ladder keeps the player in quarters")
	var floor_y: float = body.position.y
	set_key(KEY_W, true)
	await ticks(22)
	set_key(KEY_W, false)
	await ticks(3)
	check(quarters.climbing and body.position.y < floor_y - 35 and current_scene == quarters, "W physically climbs partway without changing rooms")
	var rung_y: float = body.position.y
	await ticks(12)
	check(is_equal_approx(body.position.y, rung_y), "letting go keeps the player on the ladder")
	set_key(KEY_DOWN, true)
	await ticks(30)
	set_key(KEY_DOWN, false)
	await ticks(3)
	check(not quarters.climbing and body.is_on_floor() and absf(body.position.y - floor_y) < 1, "down returns to the floor and releases the ladder")
	set_key(KEY_UP, true)
	for i in 110:
		await ticks(1)
		if current_scene != quarters:
			break
	set_key(KEY_UP, false)
	await ticks(6)
	var lab = current_scene
	if lab == quarters:
		check(false, "reaching the top enters the observation room")
		quit(1)
		return
	check(lab.name == &"Observation", "reaching the top enters the observation room")
	body = lab.get_node("Body")
	var soul = lab.get_node("Soul")
	await tap("turn")
	check(not lab.discovered and not soul.visible, "Tab keeps the observation unrevealed")
	await walk(body, 240)
	await tap("interact")
	check(lab.discovered and soul.controlled, "observation window reveals the other side")
	var body_start: Vector2 = body.position
	var sample = lab.get_node("Surface/ControlSample")
	var sample_start: Vector2 = sample.position
	await walk(soul, 440)
	check(soul.position.x < 384 and soul.position.x > 365, "standing character cannot enter one-cell duct")
	Input.action_press("crouch")
	await walk(soul, 424)
	check(soul.crouching and body.collider.shape.size.y == 40 and soul.position.x > 408, "only the crouching actor fits")
	Input.action_release("crouch")
	await tap("jump")
	await tap("dash")
	check(soul.crouching and soul.is_on_floor() and soul.charged, "release under the ceiling keeps head clear and prevents jump and dash")
	await tap("turn")
	check(body.controlled and body.position.distance_to(body_start) < 1, "body stayed at the observation window")
	# The observation gallery has a two-tier service staircase before the gate.
	await walk(body, 274)
	Input.action_press("jump")
	await walk(body, 392)
	Input.action_release("jump")
	await ticks(24)
	Input.action_press("jump")
	await walk(body, 498)
	Input.action_release("jump")
	await walk(body, 800)
	check(body.position.x > 708 and body.position.x < 736 and not lab.completed, "surface gate remains physically closed")
	await tap("turn")
	await walk(soul, 548)
	check(not soul.crouching and soul.collider.shape.size.y == 40, "headroom restores standing posture")
	Input.action_press("jump")
	await ticks(39)
	Input.action_release("jump")
	await ticks(22)
	check(absf(soul.position.y + 20 - 384) < 1, "first inspection platform supports soul")
	await walk(soul, 610)
	Input.action_press("jump")
	await ticks(9)
	await walk(soul, 705)
	Input.action_release("jump")
	await ticks(35)
	check(absf(soul.position.y + 20 - 320) < 1, "second inspection platform supports soul")
	await tap("interact")
	check(lab.engaged and sample.position == sample_start, "paired mechanism responds while ordinary sample remains still")
	await tap("turn")
	await walk(body, 848)
	await tap("interact")
	check(lab.completed and lab.get_node("HUD/Reader").visible, "cross unlocked gate and recover E-07 transfer tag")
	await tap("reset")
	check(not current_scene.discovered and not current_scene.engaged, "retry clears discovery and latch")
	await tap("reset_level")
	check(current_scene.name == &"Quarters", "F4 returns to the opening")
	quit(1 if failures else 0)
