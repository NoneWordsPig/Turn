extends "res://tests/course_rooms.gd"
## End-to-end beam propagation and physics input through the final cargo well.

func trunk() -> void:
	var floor_node = await open_scene(FLOORS[1])
	var source = floor_node.get_node("Lab17")
	var taps = floor_node.get_node("Lab18")
	var elbow = floor_node.get_node("LabAnnex09")
	var end = floor_node.get_node("Lab21")
	for middle in [taps, elbow]:
		check(not middle.optics.any(func(o): return o.kind == 0), "no local lamp in " + str(middle.name))
	check(taps.flag_on("hot_lower") and taps.flag_on("hot_upper"), "both forbidden ports start lit")
	taps.get_node("Surface/Tap9").use(taps)
	await ticks(6)
	check(taps.flag_on("tap_upper") and not elbow.flag_on("admit"), "one correct tap cannot release the shutter")
	taps.get_node("Surface/Tap33").use(taps)
	await ticks(8)
	check(elbow.flag_on("admit") and elbow.flag_on("alarm") and not end.flag_on("trunk"), "dump absorbs the admitted beam")
	elbow.get_node("Surface/Elbow").use(elbow)
	await ticks(6)
	check(elbow.flag_on("proof") and not elbow.flag_on("alarm") and end.flag_on("trunk"), "light physically reaches the fourth room")
	source.get_node("Surface/TrunkAim").use(source)
	await ticks(8)
	check(not taps.flag_on("tap_upper") and not elbow.flag_on("admit") and not end.flag_on("trunk"), "interrupt at source darkens all downstream rooms")
	source.get_node("Surface/TrunkAim").use(source)
	await ticks(8)
	check(end.flag_on("trunk"), "restoring the source restores the far receiver")

func steer(actor, target_x: float) -> void:
	for action in ["left","right"]:
		var dx: float = target_x - actor.position.x
		if (action == "left" and dx < -3) or (action == "right" and dx > 3):
			Input.action_press(action)
		else:
			Input.action_release(action)

func walk_to_ledge(actor, target_x: float) -> void:
	for frame in 90:
		steer(actor, target_x)
		await ticks(1)
		if absf(actor.position.x - target_x) < 5:
			break
	Input.action_release("left")
	Input.action_release("right")
	await ticks(7)

func jump_to_ledge(actor, target_x: float, landing_y: float, dash_frame := -1) -> void:
	Input.action_press("jump")
	for frame in 62:
		steer(actor, target_x)
		if frame == dash_frame:
			Input.action_press("dash")
		await ticks(1)
		if frame > 9 and actor.is_on_floor():
			break
	for action in ["left", "right", "jump", "dash"]:
		Input.action_release(action)
	await ticks(6)
	check(actor.is_on_floor() and absf(actor.position.y + 20 - landing_y) < 2,
		"%s lands near x=%d on the ledge at y=%d, got %s" % [actor.name, target_x, landing_y, actor.position])

func lab_annex_interlock() -> void:
	var room = await open_scene("res://floors/02_lab/LabAnnex08.tscn")
	var door: CollisionShape2D = room.get_node("Surface/Door16/CollisionShape2D")
	await jump_to_ledge(room.a, 798, 416)
	await jump_to_ledge(room.a, 798, 352)
	await walk_to_ledge(room.a, 743)
	await jump_to_ledge(room.a, 613, 288, 17)
	check(room.flag_on("transfer_mid"), "A arms the inner pilot from the midway landing")
	await tap("turn")
	await jump_to_ledge(room.b, 816, 384)
	await tap("interact")
	await ticks(32)
	check(room.flag_on("hatch_ready"), "B presets the hatch before A climbs to the crown")
	await tap("turn")
	await walk_to_ledge(room.a, 551)
	await jump_to_ledge(room.a, 425, 224, 17)
	await walk_to_ledge(room.a, 333)
	await jump_to_ledge(room.a, 271, 288)
	await tap("interact")
	await ticks(28)
	check(room.flag_on("crown") and not door.disabled, "A reaches the button before the door can open")

	await tap("turn")
	await walk_to_ledge(room.b, 972)
	await jump_to_ledge(room.b, 972, 384)
	await jump_to_ledge(room.b, 972, 320)
	await jump_to_ledge(room.b, 960, 256)
	await jump_to_ledge(room.b, 952, 192)
	await jump_to_ledge(room.b, 721, 256, 18)
	await walk_to_ledge(room.b, 675)
	await jump_to_ledge(room.b, 594, 192)
	await walk_to_ledge(room.b, 555)
	await jump_to_ledge(room.b, 473, 128)
	await walk_to_ledge(room.b, 420)
	await jump_to_ledge(room.b, 327, 160)
	check(room.flag_on("pilot") and door.disabled, "B reaches the sensor and opens the service door")
	for hatch in ["Surface/SurfaceTransferHatch", "Inner/InnerTransferHatch"]:
		check(room.get_node(hatch + "/CollisionShape2D").disabled, hatch + " retracts")

func transfer_chute() -> void:
	var floor_node = await open_scene(FLOORS[1])
	var upper = floor_node.get_node("LabAnnex08")
	var lower = floor_node.get_node("Lab17")
	var actor = floor_node.a
	floor_node.place_at_entry(actor, upper, upper.get_node("Entries/Start"))
	floor_node.select_side(1)
	actor.global_position = upper.to_global(Vector2(16.5 * 32, 14 * 32 - 21))
	floor_node.previous_positions[actor] = actor.global_position
	await ticks(12)
	check(floor_node.residents[actor] == upper and actor.is_on_floor() and upper.to_local(actor.global_position).distance_to(Vector2(528,428)) < 3, "unsolved hatch supports the player")
	upper.write_flag("crown", true, false)
	upper.write_flag("pilot", true, false)
	await ticks(125)
	check(floor_node.residents[actor] == lower and actor.is_on_floor() and lower.to_local(actor.global_position).distance_to(Vector2(528,108)) < 3, "drop onto the high lab landing: %s at %s (released %s)" % [floor_node.residents[actor].name, lower.to_local(actor.global_position), upper.flag_on("release")])

func shade_eye() -> void:
	var room = await open_scene("res://floors/04_lab_return/LabReturn25.tscn")
	room.get_node("Surface/BenchPrism").use(room)
	await ticks(6)
	check(room.flag_on("pressure") and room.flag_on("overspill") and not room.flag_on("coolant"), "a lit forbidden eye vetoes an otherwise correct setting")
	var crate = room.get_node("Surface/BeamStop")
	room.a.position = Vector2(28.45 * 32, 9 * 32 - 20)
	room.a.reset_motion()
	await ticks(4)
	Input.action_press("left")
	for frame in 130:
		await ticks(1)
		if crate.position.x < 23 * 32:
			break
	Input.action_release("left")
	await ticks(85)
	check(room.flag_on("pressure") and not room.flag_on("overspill") and room.get_node("Inner/FlashBoiler").fill == 1, "push the crate past the eye to cool B's return path")

func straight_fall() -> void:
	var room = await open_scene("res://floors/03_storage/Storage21.tscn")
	room.a.position = Vector2(30.25 * 32, 14 * 32 - 20)
	room.a.reset_motion()
	await ticks(145)
	check(room.a.position.distance_to(room.get_node("Respawn/A").position) < 4, "a straight fall hits the spikes and resets the room")

func cargo_drop(side: int) -> void:
	var room = await open_scene("res://floors/03_storage/Storage21.tscn")
	room.set_side(side)
	var actor = room.player
	# Start at the unlocked lip. Every subsequent correction uses the movement input.
	actor.position = Vector2(28.7 * 32, 14 * 32 - 20)
	actor.reset_motion()
	var second_lip := 26.8 if side == 1 else 28.6
	var third_lip := 25.4 if side == 1 else 27.5
	var outside_third := 27.7 if side == 1 else 29.6
	var phase := 0
	for frame in 360:
		var feet: float = actor.position.y + 20
		var target := second_lip
		match phase:
			0:
				if actor.is_on_floor() and feet > 700:
					phase = 1
			1:
				target = third_lip
				if actor.is_on_floor() and feet > 795:
					phase = 2
			2:
				target = outside_third
				if feet > 837:
					phase = 3
			3:
				target = 28.1
				if actor.is_on_floor() and feet > 920:
					phase = 4
			4:
				target = 26
		steer(actor, target * 32)
		if feet >= 1050 or room.busy:
			break
		await ticks(1)
	Input.action_release("left")
	Input.action_release("right")
	check(actor.position.y > 1025 and not room.busy, "controlled descent %s ends at %s" % [actor.name,actor.position])

func run() -> void:
	await trunk()
	await lab_annex_interlock()
	await transfer_chute()
	await shade_eye()
	await straight_fall()
	await cargo_drop(1)
	await cargo_drop(2)
	unload_current_scene()
	await ticks(3)
	print("Trunk and cargo well: ", errors, " failures")
	quit(int(errors > 0))
