extends "res://tests/living_descent.gd"
## 从桥下回收的右口进房，通过两侧的机关、低梁与换层门。

func tap(action: String, wait := 8) -> void:
	Input.action_press(action)
	await frames(2)
	Input.action_release(action)
	await frames(wait)

func reach_upper_dock() -> void:
	await move_to(235)
	await move_to(290, true)
	await move_to(333)
	await move_to(388, true)

func open_bridge(level, room) -> void:
	await move_to(226)
	await move_to(286, true)
	await move_to(400)
	check(room.flag_on(&"living_ring_plate"), "A stands on the upper bridge plate")
	check(room.status.text.contains(room.Bindings.hint("turn")), "the plate prompts a handoff")
	await tap("turn")
	actor = level.b
	check(room.get_node("Inner/UpperBridge").is_visible_in_tree() and not room.get_node("Surface/DuctBridge").is_visible_in_tree(), "only the inner bridge is visible on the inner side")
	await reach_upper_dock()
	await move_to(744)
	check(room.nearest() == room.get_node("Inner/BridgeTransfer"), "B reaches the transfer button on solid ground")
	await tap("interact", 28)
	check(room.flag_on(&"living_ring_transfer"), "transfer extends the lower bridge")
	await tap("turn")
	actor = level.a
	check(room.get_node("Surface/DuctBridge").is_visible_in_tree() and not room.get_node("Inner/UpperBridge").is_visible_in_tree(), "only the surface bridge is visible on the surface side")

func run() -> void:
	await open_room("Living")
	var level = current_scene
	var previous = level.get_node("LivingAnnex08")
	var room = level.get_node("Living21")
	previous.flags[&"paired"] = true
	for player in [level.a, level.b]:
		level.place_at_entry(player, previous, previous.get_node("Entries/Start"))
	level.select_side(1)
	room_origin_x = previous.global_position.x
	actor.global_position = previous.to_global(Vector2(980, 428))
	level.previous_positions[actor] = actor.global_position
	await move_to(1066)
	check(level.active == room and level.residents[level.b] == room, "enter the ring with both actors")
	room_origin_x = room.global_position.x
	var upper: CollisionShape2D = room.get_node("Inner/UpperBridge/CollisionShape2D")
	var lower: CollisionShape2D = room.get_node("Surface/DuctBridge/CollisionShape2D")
	var shutter: CollisionShape2D = room.get_node("Surface/ExitShutter/CollisionShape2D")
	check(upper.disabled and lower.disabled and not shutter.disabled, "bridges start retracted and the lab gate starts closed")
	await tap("turn")
	actor = level.b
	await reach_upper_dock()
	Input.action_press("right")
	Input.action_press("jump")
	await frames(22)
	await tap("dash", 15)
	Input.action_release("jump")
	Input.action_release("right")
	await frames(110)
	check(room.to_local(actor.global_position).distance_to(Vector2(176, 428)) < 16 and actor.is_on_floor(), "jumping and dashing across the unpowered bridge returns B to a safe spawn")
	await tap("turn")
	actor = level.a
	await open_bridge(level, room)
	await tap("reset")
	check(upper.disabled and lower.disabled and not shutter.disabled, "room reset clears the transfer and parks both bridges")
	await open_bridge(level, room)
	Input.action_press("right")
	await frames(80)
	Input.action_release("right")
	await frames(8)
	check(actor.is_on_floor() and room.to_local(actor.global_position).x < 512, "the standing actor reaches and stops at the low beam")
	check(not room.flag_on(&"living_ring_plate") and not upper.disabled and not lower.disabled, "both bridges remain supported after A leaves the plate")
	check(room.status.text.contains(room.Bindings.hint("crouch")), "the room displays the currently bound crouch key")
	Input.action_press("crouch")
	await move_to(694)
	Input.action_release("crouch")
	await frames(8)
	await move_to(749)
	check(not actor.crouching and room.nearest() == room.get_node("Surface/ExitRelease"), "A presses the exit button from the open landing")
	check(not shutter.disabled, "the transfer alone leaves the exit gate closed")
	if failures > 0:
		quit(1)
		return
	await tap("interact", 28)
	check(shutter.disabled, "the exit button opens the gate")
	Input.action_press("right")
	for i in 240:
		if current_scene != level:
			break
		await frames(1)
	Input.action_release("right")
	if current_scene == level or current_scene.scene_file_path != "res://floors/02_lab/Lab.tscn":
		failures += 1
		push_error("A should enter the lab through the floor door")
	print("Living ring: ", failures, " route failures")
	quit(int(failures > 0))
