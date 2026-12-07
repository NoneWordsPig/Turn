extends SceneTree
## 从仓库根目录运行 godot --headless --path code --script res://tests/playthrough.gd
var failed := false

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failed = true
	else:
		print("PASS ", label)

func ticks(count: int) -> void:
	for i in count:
		await physics_frame

func tap(action: String) -> void:
	Input.action_press(action)
	await ticks(2)
	Input.action_release(action)
	await ticks(2)

func jump_to_switch() -> void:
	Input.action_press("jump")
	await ticks(4)
	Input.action_press("right")
	await ticks(18)
	Input.action_release("jump")
	Input.action_release("right")

func run() -> void:
	change_scene_to_file("res://levels/Relay.tscn")
	await ticks(15)
	var level = current_scene
	var a = level.a
	var b = level.b
	var start_a: Vector2 = a.position
	var start_b: Vector2 = b.position
	check(a.is_on_floor() and b.is_on_floor() and start_a.x != start_b.x, "separate bodies at distinct spawns")
	Input.action_press("right")
	await ticks(100)
	Input.action_release("right")
	await ticks(5)
	var parked: Vector2 = a.position
	check(parked.x > start_a.x + 300 and b.position == start_b, "only A walks")
	await tap("turn")
	check(level.player == b and b.position == start_b and b.get_node("Camera2D").is_current(), "control and camera move to B")
	await jump_to_switch()
	await tap("turn")
	check(b.position.y < start_b.y - 20 and a.position == parked, "midair handoff leaves A in place")
	await ticks(60)
	check(b.is_on_floor() and b.position.y < start_b.y - 20, "inactive B lands on inner platform")
	await tap("turn")
	await tap("interact")
	await ticks(8)
	check(level.channels.get(&"A", false), "B operates inner switch")
	await tap("reset")
	await ticks(15)
	level = current_scene
	check(level.player == level.a and level.a.position == start_a and level.b.position == start_b and level.channels.is_empty(), "reset restores both bodies and link")
	await tap("turn")
	await jump_to_switch()
	await ticks(60)
	await tap("interact")
	var parked_b: Vector2 = level.b.position
	await tap("turn")
	await tap("inspect_state")
	check(level.hud.text.contains("实心"), "A sees powered surface bridge")
	Input.action_press("right")
	for frame in 480:
		await ticks(1)
		if level.a.position.x > 840:
			break
	check(level.a.position.x > 830 and level.a.is_on_floor() and level.b.position == parked_b, "A crosses bridge while B stays at switch")
	for frame in 480:
		await ticks(1)
		if current_scene != level and current_scene != null:
			break
	Input.action_release("right")
	check(current_scene.scene_file_path.ends_with("LevelTemplate.tscn"), "next level loads")
	Input.action_press("right")
	for frame in 480:
		await ticks(1)
		if current_scene.a.finished:
			break
	Input.action_release("right")
	check(current_scene.a.finished and current_scene.b.finished, "final exit completes level for both")
	var previous_id := current_scene.get_instance_id()
	current_scene.a.position.y = current_scene.fall_limit + 50
	await ticks(10)
	check(current_scene.get_instance_id() == previous_id and paused, "fall keeps the old scene during fade to black")
	await ticks(54)
	check(current_scene.get_instance_id() != previous_id and not paused and not root.get_node("RespawnFade").visible, "reloaded level is playable after the reveal")
	quit(1 if failed else 0)
