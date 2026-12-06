extends SceneTree
## 在独立平地上用输入和实际碰撞测量手感。坐标、距离单位均为像素。

var actor = preload("res://components/Player.tscn").instantiate()
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func ticks(count: int) -> void:
	for i in count:
		await physics_frame

func check(ok: bool, label: String) -> void:
	if ok:
		print("PASS ", label)
	else:
		push_error(label)
		failures += 1

func place(x: float, y: float) -> void:
	actor.reset_motion()
	actor.position = Vector2(x, y)

func stick(value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.device = 1
	event.axis = JOY_AXIS_LEFT_X
	event.axis_value = value
	Input.parse_input_event(event)

func pad(button: JoyButton, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.device = 1
	event.button_index = button
	event.pressed = pressed
	Input.parse_input_event(event)

func check_controller() -> void:
	place(0, -19)
	await ticks(8)
	stick(0.1)
	await ticks(5)
	check(is_zero_approx(actor.velocity.x), "left stick deadzone blocks drift")
	stick(.7)
	await ticks(8)
	check(actor.velocity.x > 0 and actor.velocity.x < actor.run_speed, "left stick scales movement to the right")
	stick(-1.0)
	await ticks(12)
	check(is_equal_approx(actor.velocity.x, -actor.run_speed), "left stick moves left")
	stick(0.0)
	await ticks(6)
	pad(JOY_BUTTON_A, true)
	await ticks(3)
	check(actor.velocity.y < 0, "controller A jumps")
	pad(JOY_BUTTON_A, false)
	pad(JOY_BUTTON_B, true)
	await ticks(3)
	check(actor.dash_time > 0.0, "controller B dashes")
	pad(JOY_BUTTON_B, false)

	place(0, -19)
	await ticks(8)
	var ceiling := StaticBody2D.new()
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(48, 32)
	collision.shape = shape
	ceiling.position = Vector2(90, -42)
	ceiling.add_child(collision)
	root.add_child(ceiling)
	var body: CollisionShape2D = actor.get_node("CollisionShape2D")
	var standing_height: float = body.shape.size.y
	var feet: float = body.global_position.y + standing_height * 0.5
	pad(JOY_BUTTON_RIGHT_SHOULDER, true)
	await ticks(4)
	var crouched_feet: float = body.global_position.y + body.shape.size.y * 0.5
	check(body.shape.size.y < standing_height and absf(feet - crouched_feet) < 0.2, "RB crouches while keeping feet fixed")
	stick(1.0)
	for i in 90:
		await ticks(1)
		if actor.global_position.x >= 80:
			break
	stick(0.0)
	pad(JOY_BUTTON_RIGHT_SHOULDER, false)
	await ticks(4)
	check(actor.global_position.x > 70 and body.shape.size.y < standing_height, "release RB under a low ceiling keeps a safe crouch")
	pad(JOY_BUTTON_A, true)
	pad(JOY_BUTTON_B, true)
	await ticks(3)
	check(actor.is_on_floor() and actor.dash_time <= 0, "jump and dash stay blocked under the ceiling")
	pad(JOY_BUTTON_A, false)
	pad(JOY_BUTTON_B, false)
	stick(1.0)
	await ticks(42)
	stick(0.0)
	await ticks(4)
	check(body.shape.size.y == standing_height, "leaving the low ceiling restores the standing shape")
	ceiling.queue_free()

func jump_height(hold_frames: int) -> float:
	var start_y: float = actor.position.y
	var peak := start_y
	Input.action_press("jump")
	for frame in 75:
		if frame == hold_frames:
			Input.action_release("jump")
		await ticks(1)
		peak = minf(peak, actor.position.y)
	Input.action_release("jump")
	return start_y - peak

func jump_after_edge(delay: int) -> bool:
	place(240, -19)
	await ticks(5)
	Input.action_press("right")
	for i in 30:
		await ticks(1)
		if not actor.is_on_floor():
			break
	Input.action_release("right")
	await ticks(delay)
	Input.action_press("jump")
	await ticks(2)
	Input.action_release("jump")
	return actor.velocity.y < 0.0

func run() -> void:
	var floor_body := StaticBody2D.new()
	var collider := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(512, 32)
	collider.shape = box
	floor_body.position.y = 16
	floor_body.add_child(collider)
	root.add_child(floor_body)
	root.add_child(actor)
	actor.controlled = true
	place(0, -19)
	await ticks(8)

	Input.action_press("right")
	await ticks(1)
	var first_ground_speed: float = actor.velocity.x
	check(actor.velocity.x > 0 and actor.velocity.x < actor.run_speed, "first tick moves at partial speed")
	await ticks(5)
	check(is_equal_approx(actor.velocity.x, actor.run_speed), "reaches running speed within 0.1 s")
	Input.action_release("right")
	Input.action_press("left")
	await ticks(1)
	check(actor.velocity.x > 0 and actor.velocity.x < actor.run_speed, "reversal brakes previous motion")
	await ticks(8)
	check(is_equal_approx(actor.velocity.x, -actor.run_speed), "reversal reaches full opposite speed")
	var release_x: float = actor.position.x
	Input.action_release("left")
	await ticks(6)
	var stopping_distance := absf(release_x - actor.position.x)
	check(is_zero_approx(actor.velocity.x) and stopping_distance < 8, "ground braking stops within a quarter tile")

	var short_jump := await jump_height(2)
	var medium_jump := await jump_height(9)
	var full_jump := await jump_height(40)
	print("Measured stop %.1f px; jump heights %.1f / %.1f / %.1f px" % [stopping_distance, short_jump, medium_jump, full_jump])
	check(short_jump > 24 and short_jump < medium_jump - 10 and medium_jump < full_jump - 10, "tap, medium hold and long hold give distinct jump heights")
	check(full_jump > 64 and full_jump < 96, "full jump clears a two-tile step within existing room scale")

	Input.action_press("jump")
	await ticks(4)
	Input.action_press("right")
	await ticks(1)
	check(actor.velocity.x > 0 and actor.velocity.x < first_ground_speed, "air steering accelerates more gently than ground movement")
	actor.controlled = false
	Input.action_release("right")
	Input.action_release("jump")
	await ticks(2)
	check(actor.velocity.y < -actor.jump_speed * actor.jump_release_ratio, "releasing jump after handoff does not cut the inactive actor's ascent")
	await ticks(70)
	actor.controlled = true
	check(await jump_after_edge(2), "slightly late jump succeeds after walking off edge")
	check(not await jump_after_edge(8), "expired ledge grace cannot trigger a midair jump")
	# Press and release during descent; only the near-ground input should survive landing.
	for near_floor in [false, true]:
		place(0, -42 if near_floor else -125)
		actor.velocity.y = 300.0
		await ticks(1)
		Input.action_press("jump")
		await ticks(1)
		Input.action_release("jump")
		var bounced := false
		for i in 50:
			await ticks(1)
			bounced = bounced or actor.velocity.y < 0
		check(bounced == near_floor, "landing consumes only a recent buffered tap (near=%s)" % near_floor)

	# Replay the same left dash with and without camera feedback.
	var camera: Camera2D = actor.get_node("Camera2D")
	var rest := Vector2(5, 3)
	camera.offset = rest
	var first_path := PackedVector2Array()
	for strength in [2.0, 0.0]:
		place(0, -19)
		await ticks(5)
		actor.facing = -1.0
		actor.dash_shake_pixels = strength
		Input.action_press("dash")
		var path := PackedVector2Array()
		var max_offset := 0.0
		for frame in 14:
			await ticks(1)
			path.append(actor.position)
			max_offset = maxf(max_offset, camera.offset.distance_to(rest))
			if frame == 1:
				Input.action_release("dash")
		check(path[0].x <= 0 and path[1].x < 0 and camera.offset.is_equal_approx(rest), "left dash advances and camera returns to rest")
		if strength > 0:
			first_path = path
			check(max_offset > 0 and max_offset <= strength, "player camera shakes within the configured amplitude")
		else:
			check(is_zero_approx(max_offset) and path == first_path, "zero shake produces identical physics without camera motion")

	await check_controller()
	quit(1 if failures else 0)
