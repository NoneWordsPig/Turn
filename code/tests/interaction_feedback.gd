extends SceneTree

const Player = preload("res://scripts/player.gd")
var errors := 0

func _initialize() -> void:
	run.call_deferred()

func check(condition: bool, label: String) -> void:
	if condition:
		print("PASS ", label)
	else:
		errors += 1
		push_error(label)

func ticks(count: int) -> void:
	for i in count:
		await physics_frame

func send(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func use() -> void:
	Input.action_press("interact")
	await ticks(2)
	Input.action_release("interact")

func stick_y(value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = JOY_AXIS_LEFT_Y
	event.axis_value = value
	send(event)

func check_reader(room) -> void:
	var reader = room.get_node("HUD/Reader")
	reader.present("维修记录\n" + "逐行核对压力与回波。\n".repeat(45))
	await ticks(20)
	var bar: VScrollBar = reader.get_node("Text").get_v_scroll_bar()
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel.pressed = true
	wheel.factor = 1.0
	for i in 12:
		send(wheel.duplicate())
	await ticks(2)
	check(is_equal_approx(bar.value, 24.0), "a wheel burst advances one line")
	var down := InputEventKey.new()
	down.keycode = KEY_DOWN
	down.pressed = true
	send(down)
	await ticks(8)
	var echo := down.duplicate() as InputEventKey
	echo.echo = true
	send(echo)
	await ticks(4)
	check(is_equal_approx(bar.value, 48.0), "key repeat does not skip the rest of the page")
	await ticks(28)
	check(bar.value >= 72 and bar.value <= 120, "held arrow repeats at a reading pace")
	down.pressed = false
	send(down)
	var before := bar.value
	var up := InputEventJoypadButton.new()
	up.button_index = JOY_BUTTON_DPAD_UP
	up.pressed = true
	send(up)
	await ticks(3)
	up.pressed = false
	send(up)
	check(is_equal_approx(bar.value, before - 24), "gamepad D-pad moves one line back")
	before = bar.value
	stick_y(0.9)
	await ticks(2)
	check(is_equal_approx(bar.value, before + 24), "stick down advances one line")
	stick_y(-0.9)
	await ticks(2)
	check(is_equal_approx(bar.value, before), "reversing the stick immediately scrolls back up")
	await ticks(30)
	check(bar.value < before, "holding the stick up repeats upward")
	stick_y(0.08)
	await ticks(2)
	before = bar.value
	await ticks(30)
	check(is_equal_approx(bar.value, before), "stick drift after release does not scroll")
	bar.value = bar.max_value
	var bottom := bar.value
	stick_y(1.0)
	await ticks(3)
	stick_y(-1.0)
	await ticks(3)
	check(is_equal_approx(bar.value, bottom - 24), "stick reverses away from the end of a document")
	stick_y(0.0)
	var pad_down := InputEventJoypadButton.new()
	pad_down.button_index = JOY_BUTTON_DPAD_DOWN
	pad_down.pressed = true
	send(pad_down)
	await ticks(2)
	pad_down.pressed = false
	send(pad_down)
	up.pressed = true
	send(up)
	await ticks(2)
	check(is_equal_approx(bar.value, bottom - 24), "D-pad down then up leaves the last line")
	up.pressed = false
	send(up)
	reader.dismiss()
	reader.present(reader.content)
	await ticks(2)
	check(is_zero_approx(bar.value), "reopened archive starts at the top")
	reader.dismiss()

func run() -> void:
	var room = load("res://tests/fixtures/FlatRoom.tscn").instantiate()
	var lever = load("res://scenes/devices/Lever.tscn").instantiate()
	lever.flag = &"feed"
	lever.position = Vector2(127,284)
	room.get_node("Surface").add_child(lever)
	var button = load("res://scenes/devices/Button.tscn").instantiate()
	button.flag = &"relay"
	button.position = Vector2(179,284)
	room.get_node("Inner").add_child(button)
	root.add_child(room)
	current_scene = room
	await ticks(10)
	await check_reader(room)
	await use()
	check(room.a.hand_motion == Player.Motion.PUSH_ONCE and not room.flag_on("feed"), "outer lever reaches before the channel flips")
	await ticks(8)
	check(room.flag_on("feed") and room.a.get_node("Figure").frame_coords.y == Player.Motion.PUSH_ONCE, "push contact moves the lever")
	await ticks(10)
	await use()
	check(room.a.hand_motion == Player.Motion.PULL_ONCE, "reversing the lever uses the pull clip")
	await ticks(16)
	check(not room.flag_on("feed") and room.a.hand_motion == Player.Motion.IDLE, "pull releases after one cycle")
	await use()
	room.respawn(room.a)
	await ticks(60)
	check(not room.flag_on("feed") and room.a.hand_motion == Player.Motion.IDLE, "death before contact cancels the pending lever operation")
	room.set_side(2)
	await use()
	check(room.b.hand_motion == Player.Motion.PRESS and not room.flag_on("relay"), "inner finger reaches before pressing")
	await ticks(5)
	var inner_row: int = Player.FRAME_COUNTS.size() + Player.Motion.PRESS
	check(room.flag_on("relay") and room.b.get_node("Figure").frame_coords.y == inner_row and button.skin.animation == &"press", "inner press frame and device contact coincide")
	await ticks(12)
	await use()
	check(room.b.hand_motion == Player.Motion.IDLE, "used one-shot button does not replay")
	room.set_side(1)
	check(not room.b.is_visible_in_tree() and not button.is_visible_in_tree() and not room.get_node("Inner/Terrain").is_visible_in_tree(), "surface hides the spirit, inner button and inner terrain")
	var parked: Vector2 = room.b.position
	room.a.position.x += 96
	var before_death: Vector2 = room.a.position
	room.respawn(room.a)
	var cover = root.get_node("RespawnFade")
	var black: ColorRect = cover.get_node("Black")
	await ticks(10)
	check(cover.visible and black.color.a > 0 and black.color.a < 1 and room.a.position == before_death, "death position stays visible during fade to black")
	var darkening := black.color.a
	await ticks(8)
	check(black.color.a > darkening and room.a.position == before_death, "screen keeps darkening before the respawn")
	await ticks(10)
	check(black.color == Color.BLACK and room.a.position == room.get_node("Respawn/A").position, "respawn relocates under a full black frame")
	await ticks(14)
	check(black.color.a > 0 and black.color.a < 1, "black frame fades into the room")
	await ticks(22)
	check(not cover.visible and room.b.position.distance_to(parked) < 1, "fade clears without relocating the other character")
	await check_sample_room_respawn()
	quit(1 if errors else 0)

func check_sample_room_respawn() -> void:
	remove_meta("turn_run")
	change_scene_to_file("res://floors/story/lab/Lab_SampleRoom.tscn")
	await scene_changed
	await ticks(8)
	var room = current_scene
	room.set_side(2)
	var body_position: Vector2 = room.a.global_position
	var cover = root.get_node("RespawnFade")
	for attempt in 2:
		room.b.global_position = room.get_node("Inner/Guard").global_position
		await ticks(12)
		check(cover.visible and paused, "armed sample-room spikes trigger soul death")
		await ticks(100)
		check(not cover.visible and not paused, "sample-room spike death reveals the room and resumes physics")
		if paused:
			return
		check(room.b.position.distance_to(room.get_node("Respawn/B").position) < 2 and room.a.global_position.distance_to(body_position) < 1, "only the soul returns to its marker")
		var before: float = room.b.position.x
		Input.action_press("right")
		await ticks(8)
		Input.action_release("right")
		check(room.b.position.x > before + 4, "soul responds to movement after the reveal")
