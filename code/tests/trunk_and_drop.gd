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

func paired_hoist_exit() -> void:
	var room = await open_scene("res://floors/04_lab_return/LabReturn06.tscn")
	var lift = room.get_node("Surface/Elevator6")
	room.a.position = Vector2(817, 300)
	room.a.reset_motion()
	await ticks(10)
	await jump_to_ledge(room.a, 756, 256)
	await walk_to_ledge(room.a, 670)
	await ticks(50)
	check(room.flag_on("anchor_a"), "A can return from the door landing to the empty hoist")
	await tap("turn")
	await jump_to_ledge(room.b, 242, 384)
	await walk_to_ledge(room.b, 476)
	await jump_to_ledge(room.b, 543, 352)
	await jump_to_ledge(room.b, 593, 288)
	await ticks(145)
	check(room.flag_on("at_height"), "B can reach the inner anchor from the entrance and send up A")
	await tap("turn")
	await walk_to_ledge(room.a, 735)
	check(room.flag_on("top"), "A checks in on the upper landing")
	await tap("turn")
	await walk_to_ledge(room.b, 628)
	await ticks(145)
	check(room.flag_on("empty"), "B leaves the anchor and waits for the hoist to return")
	await tap("interact")
	await ticks(55)
	check(room.flag_on("returned") and is_zero_approx(lift.distance), "the reset lever opens the gate and holds the hoist at home")
	await tap("turn")
	await walk_to(room.a, 935)
	await ticks(15)
	check(room.a.is_on_floor() and room.a.position.x > 896, "A can walk down the exit steps and through both doors")

func double_circuit_exit() -> void:
	var room = await open_scene("res://floors/04_lab_return/LabReturnAnnex04.tscn")
	await walk_to_ledge(room.a, 260)
	await jump_to_ledge(room.a, 305, 384)
	check(room.flag_on("contact"), "A can jump to the first contact from the starting floor")
	await tap("turn")
	check(not room.get_node("Surface/Elevator27").visible, "the outer hoist does not draw through the inner floor")
	await walk_to_ledge(room.b, 292)
	await jump_to_ledge(room.b, 419, 448)
	await walk_to_ledge(room.b, 430)
	await tap("interact")
	await ticks(36)
	check(room.flag_on("ray"), "B turns the mirror from the floor")
	await tap("turn")
	await jump_to_ledge(room.a, 353, 320)
	await walk_to_ledge(room.a, 433)
	await ticks(12)
	await walk_to_ledge(room.a, 463)
	await jump_to_ledge(room.a, 520, 384)
	await walk_to_ledge(room.a, 562)
	await jump_to_ledge(room.a, 562, 320)
	await jump_to_ledge(room.a, 562, 256)
	await tap("interact")
	await ticks(30)
	check(room.flag_on("charged"), "A reaches and operates the upper charge latch")
	await tap("turn")
	await walk_to_ledge(room.b, 766)
	await jump_to_ledge(room.b, 776, 384)
	await jump_to_ledge(room.b, 787, 320)
	await jump_to_ledge(room.b, 785, 256)
	await jump_to_ledge(room.b, 735, 224)
	await ticks(95)
	check(room.flag_on("lookout") and not room.flag_on("ray") and room.flag_on("passage_open"), "B can hold the upper lookout until the shutter cuts the beam")
	await tap("turn")
	await jump_to_ledge(room.a, 672, 352)
	await jump_to_ledge(room.a, 751, 288)
	await walk_to(room.a, 930)
	await ticks(16)
	check(room.a.is_on_floor() and room.a.position.x > 864, "A reaches the open exit shaft")

func rack_catch_exit() -> void:
	var room = await open_scene("res://floors/04_lab_return/LabReturn14.tscn")
	var step: CollisionShape2D = room.get_node("Surface/CatchStep/CollisionShape2D")
	check(step.disabled, "the catch step starts retracted")
	await jump_to_ledge(room.a, 240, 384)
	check(room.flag_on("operator"), "A triggers the sensor for B's lever")
	await tap("turn")
	# Start B at the remote lever to replay the loading and return sequence.
	room.b.position = Vector2(688, 140)
	room.b.reset_motion()
	await ticks(8)
	await tap("interact")
	await ticks(160)
	check(room.flag_on("send") and room.flag_on("load") and not step.disabled, "the loaded piston deploys the bridge and step")
	await tap("turn")
	await walk_to_ledge(room.a, 392)
	await jump_to_ledge(room.a, 578, 384, 14)
	await walk_to_ledge(room.a, 587)
	await jump_to_ledge(room.a, 629, 336)
	await tap("interact")
	await ticks(30)
	check(not room.flag_on("caught"), "the catch remains out of reach on the middle step")
	await jump_to_ledge(room.a, 594, 288)
	await tap("interact")
	await ticks(35)
	check(room.flag_on("caught") and not room.flag_on("passage_open"), "A can operate the catch on the upper deck")
	await tap("turn")
	await tap("interact")
	await ticks(145)
	check(room.flag_on("home") and room.flag_on("passage_open"), "B retracts the piston and opens the exit")
	await tap("turn")
	await walk_to(room.a, 908)
	await ticks(15)
	check(room.a.is_on_floor() and room.a.position.x > 864, "A passes through the exit after operating the catch")

func breach_perch_exit() -> void:
	var room = await open_scene("res://floors/04_lab_return/LabReturn15.tscn")
	var door: CollisionShape2D = room.get_node("Surface/Door21/CollisionShape2D")
	await walk_to_ledge(room.a, 326)
	await jump_to_ledge(room.a, 373, 384)
	await walk_to_ledge(room.a, 401)
	await tap("dash")
	await ticks(38)
	check(room.flag_on("breach"), "the beam reaches the receiver after A breaks the wall")
	await walk_to_ledge(room.a, 555)
	await jump_to_ledge(room.a, 659, 384)
	await walk_to_ledge(room.a, 716)
	await walk_to_ledge(room.a, 680)
	check(room.a.position.x < 700 and room.a.is_on_floor(), "A can walk under the middle deck from the right")
	await jump_to_ledge(room.a, 672, 320)
	await jump_to_ledge(room.a, 685, 256)
	await jump_to_ledge(room.a, 696, 192)
	await ticks(8)
	check(room.flag_on("perch"), "A can climb from the right landing to the upper sensor")
	await tap("turn")
	# Start B at the lever to exercise the new Surface route and the real interlock.
	room.b.position = Vector2(752, 108)
	room.b.reset_motion()
	await ticks(8)
	await tap("interact")
	await ticks(35)
	check(room.flag_on("remote") and door.disabled == false, "B's lever enables the repair socket")
	await tap("turn")
	await jump_to_ledge(room.a, 634, 128)
	await walk_to_ledge(room.a, 560)
	await ticks(34)
	await tap("interact")
	await ticks(39)
	check(room.flag_on("socket") and door.disabled, "A can return to the repair socket and open the door")
	await walk_to(room.a, 900)
	await ticks(18)
	check(room.a.is_on_floor() and room.a.position.x > 864, "A reaches the far side of the opened door")

func lab_annex_interlock() -> void:
	var room = await open_scene("res://floors/02_lab/LabAnnex08.tscn")
	var door: CollisionShape2D = room.get_node("Surface/Door16/CollisionShape2D")
	await tap("turn")
	await jump_to_ledge(room.b, 888, 416)
	await jump_to_ledge(room.b, 816, 384)
	await tap("interact")
	check(not room.flag_on("hatch_ready") and room.notice.contains("中台感应器"), "the reachable inner pilot explains the missing surface signal")
	await tap("turn")
	await jump_to_ledge(room.a, 798, 416)
	await jump_to_ledge(room.a, 798, 352)
	await walk_to_ledge(room.a, 743)
	await jump_to_ledge(room.a, 613, 288, 17)
	check(room.flag_on("transfer_mid"), "A arms the inner pilot from the midway landing")
	await tap("turn")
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
	await jump_to_ledge(room.b, 850, 224)
	await walk_to_ledge(room.b, 810)
	await jump_to_ledge(room.b, 681, 256)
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

func final_bay_exit() -> void:
	var level = await open_scene(FLOORS[3])
	var room = level.get_node("LabReturn17")
	var x: float = room.position.x
	var y: float = room.position.y
	for actor in [level.a, level.b]:
		level.place_at_entry(actor, room, room.get_node("Entries/Start"))
	level.select_side(1)
	await ticks(8)
	await walk_to_ledge(level.a, x + 240)
	await ticks(10)
	check(room.flag_on("c1"), "A pushes the box onto the first scale")
	await tap("turn")
	await walk_to(level.b, x + 395)
	await ticks(12)
	check(room.flag_on("balanced"), "B weighs the second scale")
	await tap("turn")
	await jump_to_ledge(level.a, x + 216, y + 384)
	await jump_to_ledge(level.a, x + 300, y + 352)
	await jump_to_ledge(level.a, x + 368, y + 320)
	await tap("interact")
	await ticks(32)
	check(room.flag_on("released"), "A operates the original release button")
	await walk_to_ledge(level.a, x + 294)
	await walk_to_ledge(level.a, x + 208)
	await walk_to_ledge(level.a, x + 156)
	await ticks(18)
	await walk_to(level.a, x + 345)
	check(room.flag_on("unequal"), "A moves the box off the first scale while B stays on the second")
	await walk_to(level.a, x + 403)
	await jump_to_ledge(level.a, x + 517, y + 448)
	await walk_to(level.a, x + 930)
	Input.action_press("right")
	await ticks(28)
	Input.action_release("right")
	check(current_scene.scene_file_path == "res://main_menu/MainMenu.tscn", "the unchanged puzzle leads straight to the departure door")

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
	await descend_cargo_well(room, actor, side, 0.0)
	check(actor.position.y > 1025 and not room.busy, "controlled descent %s ends at %s" % [actor.name,actor.position])

func descend_cargo_well(room, actor, side: int, origin_x: float) -> void:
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
		steer(actor, origin_x + target * 32)
		if feet >= 1050 or room.busy:
			break
		await ticks(1)
	Input.action_release("left")
	Input.action_release("right")

func return_car_interlock() -> void:
	var level = await open_scene(FLOORS[2])
	var room = level.get_node("Storage21")
	var origin: float = room.position.x
	var a = level.a
	var b = level.b
	var car = room.get_node("Inner/InnerReturnCar")
	var gate: CollisionShape2D = room.get_node("Surface/BottomLock/CollisionShape2D")
	room.local[&"summit"] = true
	for actor in [a, b]:
		level.place_at_entry(actor, room, room.get_node("Entries/Start"))
		actor.global_position = room.to_global(Vector2(918 if actor == a else 875, 428))
		actor.reset_motion()
		level.previous_positions[actor] = actor.global_position
	level.select_side(1)
	await ticks(1)
	await descend_cargo_well(room, a, 1, origin)
	await ticks(8)
	await walk_to_ledge(a, origin + 858)
	check(a.position.y > 1025 and not gate.disabled and a.position.x < origin + 864, "A reaches the locked exit at the bottom")
	await tap("turn")
	await walk_to_ledge(b, origin + 918)
	await descend_cargo_well(room, b, 2, origin)
	await ticks(8)
	await walk_to_ledge(b, origin + 721)
	await walk_to_ledge(b, origin + 563)
	check(room.nearest() == room.get_node("Inner/BottomVent") and is_zero_approx(car.distance), "B reaches the vent beside the parked lift")
	await tap("interact")
	await ticks(28)
	check(room.flag_on("vented") and not gate.disabled, "venting calls the lift while the exit stays locked")
	await jump_to_ledge(b, origin + 521, 1024)
	for frame in 370:
		if car.distance >= 479.9:
			break
		await ticks(1)
	await ticks(4)
	check(car.distance >= 479.9 and absf(b.position.y - 524) < 2, "B rides to the maintenance landing")
	await walk_to_ledge(b, origin + 468)
	check(room.nearest() == room.get_node("Inner/ExitRelease"), "B reaches the exit interlock at the upper landing")
	await tap("interact")
	await ticks(29)
	check(room.flag_on("exit_ready") and gate.disabled, "the upper interlock opens A's exit")
	await tap("turn")
	Input.action_press("right")
	for frame in 110:
		if current_scene == null or current_scene != level:
			break
		await ticks(1)
	Input.action_release("right")
	await ticks(25)
	check(current_scene != null and current_scene.scene_file_path == FLOORS[3], "A reaches the next floor through the released exit")

func weigh_and_unload() -> void:
	var level = await open_scene(FLOORS[2])
	var bridge_room = level.get_node("Storage02")
	var origin: float = bridge_room.position.x
	for actor in [level.a, level.b]:
		level.place_at_entry(actor, bridge_room, bridge_room.get_node("Entries/Start"))
	level.select_side(1)
	await ticks(15)
	await jump_to_ledge(level.a, origin + 215, 416)
	await jump_to_ledge(level.a, origin + 268, 384)
	await walk_to_ledge(level.a, origin + 520)
	await ticks(20)
	check(bridge_room.flag_on("mass") and not bridge_room.flag_on("release"), "crate lands on the scale and powers only the bridge")
	await tap("turn")
	await jump_to_ledge(level.b, origin + 247, 384)
	await jump_to_ledge(level.b, origin + 349, 320)
	await walk_to_ledge(level.b, origin + 383)
	await jump_to_ledge(level.b, origin + 477, 256)
	await walk_to_ledge(level.b, origin + 492)
	check(bridge_room.flag_on("release"), "B reaches the bridge exit detector")
	await tap("turn")
	await jump_to_ledge(level.a, origin + 562, 416)
	await walk_to_ledge(level.a, origin + 614)
	await walk_to_ledge(level.a, origin + 800)
	await walk_to_ledge(level.a, origin + 1055)
	await ticks(25)

	var lift_room = level.get_node("Storage07")
	check(level.active == lift_room, "cross the powered bridge and exit into the lift room")
	origin = lift_room.position.x
	var lift = lift_room.get_node("Surface/Elevator6")
	await walk_to_ledge(level.a, origin + 166)
	await jump_to_ledge(level.a, origin + 216, 384)
	await jump_to_ledge(level.a, origin + 278, 348)
	await walk_to_ledge(level.a, origin + 479)
	await jump_to_ledge(level.a, origin + 528, 352)
	await walk_to_ledge(level.a, origin + 554)
	await jump_to_ledge(level.a, origin + 600, 416)
	await walk_to_ledge(level.a, origin + 665)
	await ticks(12)
	check(not lift_room.flag_on("mass") and is_zero_approx(lift.distance) and level.a.is_on_floor()
		and absf(level.a.position.x - origin - 665) < 8 and absf(level.a.position.y - 428) < 2,
		"A boards the lift before the crate weighs down the scale")
	await tap("turn")
	await jump_to_ledge(level.b, origin + 218, 384)
	await walk_to_ledge(level.b, origin + 421)
	await ticks(12)
	check(lift_room.flag_on("mass") and lift.distance > 0 and not lift_room.flag_on("arrival"),
		"the crate lifts A as soon as B weighs the scale")
	await jump_to_ledge(level.b, origin + 420, 352)
	await jump_to_ledge(level.b, origin + 509, 288)
	await jump_to_ledge(level.b, origin + 532, 256)
	check(lift_room.flag_on("arrival") and not lift_room.flag_on("delivery"), "B reaches the high detector while the crate weighs the scale")
	await ticks(250)
	check(is_equal_approx(lift.distance, 160.0) and absf(level.a.position.y - 268) < 2,
		"A and the loaded lift stay at the top while B works")
	await tap("turn")
	await jump_to_ledge(level.a, origin + 754, 256)
	await walk_to_ledge(level.a, origin + 826)
	await ticks(20)
	check(lift_room.flag_on("delivery") and not lift_room.flag_on("empty") and level.a.position.x < origin + 832,
		"A verifies delivery but the closed gates still block the loaded exit")
	await tap("turn")
	await walk_to_ledge(level.b, origin + 458)
	await walk_to_ledge(level.b, origin + 469)
	await ticks(24)
	await walk_to_ledge(level.b, origin + 525)
	await ticks(12)
	await walk_to_ledge(level.b, origin + 380)
	await ticks(20)
	check(lift_room.flag_on("empty") and not lift_room.flag_on("mass"), "B returns to the far side of the crate and unloads the scale")
	await ticks(110)
	check(is_zero_approx(lift.distance), "the lift returns to the bottom after unloading")
	await tap("turn")
	await walk_to_ledge(level.a, origin + 1055)
	await ticks(25)
	check(level.active == level.get_node("Storage08"), "A passes both gates after unloading")
	await spring_delivery(level)

func spring_delivery(level) -> void:
	var room = level.get_node("Storage08")
	var origin: float = room.position.x
	var a = level.a
	var b = level.b
	await walk_to_ledge(a, origin + 176)
	await jump_to_ledge(a, origin + 226, 416)
	await walk_to_ledge(a, origin + 302)
	await ticks(8)
	check(room.flag_on("loaded") and not room.flag_on("received"), "A loads the cargo tray without firing it")
	await jump_to_ledge(a, origin + 355, 380)
	await jump_to_ledge(a, origin + 439, 384)
	await walk_to_ledge(a, origin + 533)
	# Walking off the receiving shelf onto the spring reaches the first high foothold.
	for frame in 115:
		steer(a, origin + 604)
		await ticks(1)
		if a.is_on_floor() and absf(a.position.y - 300) < 2:
			break
	Input.action_release("left")
	Input.action_release("right")
	await ticks(8)
	check(a.is_on_floor() and absf(a.position.y - 300) < 2, "the player spring boosts A onto the high foothold without a jump input")
	await jump_to_ledge(a, origin + 611, 256)
	await jump_to_ledge(a, origin + 616, 192)
	await walk_to_ledge(a, origin + 664)
	check(room.flag_on("perch") and not room.flag_on("delivered"), "A confirms the load from the upper platform")
	await tap("turn")
	await jump_to_ledge(b, origin + 226, 416)
	await walk_to_ledge(b, origin + 293)
	await jump_to_ledge(b, origin + 365, 380)
	await jump_to_ledge(b, origin + 479, 448)
	await walk_to_ledge(b, origin + 523)
	await jump_to_ledge(b, origin + 572, 384)
	await jump_to_ledge(b, origin + 655, 320)
	await jump_to_ledge(b, origin + 751, 256)
	await tap("interact")
	await ticks(86)
	check(room.flag_on("received") and room.flag_on("delivered"), "B fires the cargo onto the receiving scale and opens the shaft")
	await tap("turn")
	await walk_to_ledge(a, origin + 753)
	await walk_to_ledge(a, origin + 808)
	await walk_to_ledge(a, origin + 938)
	await ticks(10)
	var upper_room = level.get_node("StorageAnnex05")
	Input.action_press("jump")
	for frame in 180:
		if a.position.y < upper_room.position.y + 412:
			Input.action_press("left")
		await ticks(1)
		if level.residents[a] == upper_room and a.position.x < origin + 882:
			break
	Input.action_release("jump")
	Input.action_release("left")
	await ticks(32)
	check(level.residents[a] == upper_room and a.is_on_floor(), "A exits through the unlocked shaft and lands in the next room")

func low_belt_delivery() -> void:
	var level = await open_scene(FLOORS[2])
	var room = level.get_node("StorageAnnex06")
	var origin: Vector2 = room.position
	var a = level.a
	var b = level.b
	var deck: CollisionShape2D = room.get_node("Inner/UnloadingDeck/CollisionShape2D")
	var gate: CollisionShape2D = room.get_node("Surface/Door7/CollisionShape2D")
	for actor in [a, b]:
		level.place_at_entry(actor, room, room.get_node("Entries/Start"))
	level.select_side(1)
	await ticks(15)
	check(deck.disabled and not gate.disabled, "the empty scale leaves the inspection foothold retracted and the exit shut")
	await tap("turn")
	await jump_to_ledge(b, origin.x + 803, origin.y + 416)
	await jump_to_ledge(b, origin.x + 731, origin.y + 448)
	await walk_to_ledge(b, origin.x + 553)
	await ticks(10)
	check(room.flag_on("midload") and not deck.disabled, "B weighs the box and extends the inspection foothold")
	await jump_to_ledge(b, origin.x + 523, origin.y + 412)
	await jump_to_ledge(b, origin.x + 434, origin.y + 352)
	await jump_to_ledge(b, origin.x + 357, origin.y + 288)
	await walk_to_ledge(b, origin.x + 336)
	await tap("interact")
	await ticks(30)
	check(room.flag_on("safe") and not gate.disabled, "B reaches the inspection button by way of the foothold")
	await walk_to_ledge(b, origin.x + 422)
	await walk_to_ledge(b, origin.x + 470)
	await ticks(15)
	await walk_to_ledge(b, origin.x + 612)
	await ticks(10)
	check(not room.flag_on("midload") and deck.disabled and gate.disabled and room.flag_on("passage_open"),
		"B returns to unload the box, retracting the foothold and opening the exit")
	await tap("turn")
	await jump_to_ledge(a, origin.x + 802, origin.y + 384)
	await walk_to_ledge(a, origin.x + 730)
	await jump_to_ledge(a, origin.x + 665, origin.y + 320)
	await jump_to_ledge(a, origin.x + 555, origin.y + 288)
	await jump_to_ledge(a, origin.x + 468, origin.y + 352)
	await jump_to_ledge(a, origin.x + 325, origin.y + 384, 17)
	await walk_to_ledge(a, origin.x + 79)
	await ticks(12)
	var upper = level.get_node("Storage10")
	Input.action_press("jump")
	for frame in 180:
		if a.position.y < origin.y - 161:
			Input.action_press("right")
		await ticks(1)
		if level.residents[a] == upper and a.position.x > origin.x + 138:
			break
	Input.action_release("jump")
	Input.action_release("right")
	await ticks(35)
	check(level.residents[a] == upper and a.is_on_floor(), "A takes the unlocked shaft to the next room")

func ram_lockstep() -> void:
	var level = await open_scene(FLOORS[2])
	var room = level.get_node("StorageAnnex09")
	var origin: float = room.position.x
	var a = level.a
	var b = level.b
	var ram = room.get_node("Surface/Piston6")
	var lever = room.get_node("Inner/RamLever")
	var door: CollisionShape2D = room.get_node("Surface/Door5/CollisionShape2D")
	var step: CollisionShape2D = room.get_node("Inner/ScaleStep/CollisionShape2D")
	for actor in [a, b]:
		level.place_at_entry(actor, room, room.get_node("Entries/Start"))
	level.select_side(1)
	await ticks(15)
	check(step.disabled and not door.disabled, "the empty scale leaves the step retracted and the door shut")
	await jump_to_ledge(a, origin + 217, 416)
	await jump_to_ledge(a, origin + 267, 352)
	await walk_to_ledge(a, origin + 520)
	await ticks(20)
	check(room.flag_on("mass") and not step.disabled and not door.disabled, "weighing the crate extends B's step while the door stays shut")
	await tap("turn")
	await jump_to_ledge(b, origin + 233, 416)
	await walk_to_ledge(b, origin + 286)
	await jump_to_ledge(b, origin + 397, 480)
	await walk_to_ledge(b, origin + 438)
	await jump_to_ledge(b, origin + 505, 416)
	await walk_to_ledge(b, origin + 541)
	await jump_to_ledge(b, origin + 620, 352)
	await jump_to_ledge(b, origin + 555, 288)
	await jump_to_ledge(b, origin + 613, 224)
	await walk_to_ledge(b, origin + 579)
	await jump_to_ledge(b, origin + 502, 160)
	await walk_to_ledge(b, origin + 477)
	check(room.nearest() == lever and not room.flag_on("ram_on"), "B reaches the lever via the step without starting the ram")
	await tap("interact")
	await ticks(26)
	check(room.flag_on("ram_on") and ram.distance > 0 and not door.disabled, "the lever starts the ram and the door waits for the end of travel")
	await ticks(140)
	check(room.flag_on("ram_extended") and room.flag_on("mass") and door.disabled, "the loaded scale and extended ram open the door")
	await tap("turn")
	await jump_to_ledge(a, origin + 581, 416)
	await walk_to_ledge(a, origin + 789)
	await walk_to_ledge(a, origin + 1058)
	await ticks(25)
	check(level.residents[a] == level.get_node("Storage13"), "A exits into the next room")

func freight_handoff() -> void:
	var level = await open_scene(FLOORS[2])
	var room = level.get_node("StorageAnnex10")
	var origin: Vector2 = room.position
	var a = level.a
	var b = level.b
	var box = room.get_node("Surface/FreightBox")
	var lift = room.get_node("Surface/Elevator1")
	for actor in [a, b]:
		level.place_at_entry(actor, room, room.get_node("Entries/Start"))
	level.select_side(1)
	await ticks(15)
	await walk_to_ledge(a, origin.x + 689)
	await ticks(10)
	check(room.flag_on("loaded") and not room.flag_on("summit"), "A can push the box onto the dispatch scale with the lift at the bottom")
	await jump_to_ledge(a, origin.x + 650, origin.y + 412)
	await jump_to_ledge(a, origin.x + 578, origin.y + 416)
	await tap("turn")
	check(not a.visible and not lift.visible and not box.visible and room.get_node("Surface/ShaftGrate1").visible,
		"the floor hides the dispatch side and still shows the shared shaft hatch")
	await jump_to_ledge(b, origin.x + 791, origin.y + 384)
	await walk_to_ledge(b, origin.x + 776)
	await jump_to_ledge(b, origin.x + 707, origin.y + 320)
	await walk_to_ledge(b, origin.x + 650)
	await jump_to_ledge(b, origin.x + 621, origin.y + 256)
	await walk_to_ledge(b, origin.x + 607)
	await jump_to_ledge(b, origin.x + 531, origin.y + 192)
	await walk_to_ledge(b, origin.x + 493)
	await tap("interact")
	await ticks(142)
	check(is_equal_approx(lift.distance, 224.0) and absf(a.position.y - origin.y - 172) < 2, "B raises A to the top landing")
	await tap("turn")
	check(a.visible and lift.visible, "the rider and lift are visible again on the dispatch side")
	await jump_to_ledge(a, origin.x + 497, origin.y + 192)
	await walk_to_ledge(a, origin.x + 454)
	check(room.flag_on("summit") and not room.flag_on("unloaded"), "A confirms the load from the upper platform")
	await tap("turn")
	await walk_to_ledge(b, origin.x + 566)
	await ticks(36)
	check(room.nearest() == room.get_node("Inner/ReceivingDesk"), "B drops from the power handle to the receiving desk")
	await tap("interact")
	await ticks(28)
	check(room.world_of(box) == 2 and room.flag_on("at_dock") and not room.flag_on("loaded") and room.flag_on("lift_authorized"),
		"receiving transfers the box and leaves the lift available")
	await walk_to_ledge(b, origin.x + 594)
	await ticks(35)
	await walk_to_ledge(b, origin.x + 510)
	await jump_to_ledge(b, origin.x + 457, origin.y + 412)
	await walk_to_ledge(b, origin.x + 426)
	await ticks(14)
	await walk_to_ledge(b, origin.x + 557)
	await ticks(15)
	check(room.flag_on("stowed") and room.flag_on("unloaded"), "B clears the box and pushes it onto the final scale")
	await tap("turn")
	await jump_to_ledge(a, origin.x + 358, origin.y + 192)
	await walk_to_ledge(a, origin.x + 323)
	await ticks(18)
	await walk_to_ledge(a, origin.x + 245)
	await ticks(25)
	await walk_to_ledge(a, origin.x + 176)
	await ticks(28)
	await walk_to_ledge(a, origin.x + 78)
	await ticks(55)
	check(level.residents[a] == level.get_node("StorageAnnex11"), "A uses the open shaft into the next room")

func run() -> void:
	await paired_hoist_exit()
	await double_circuit_exit()
	await rack_catch_exit()
	await breach_perch_exit()
	await trunk()
	await lab_annex_interlock()
	await transfer_chute()
	await final_bay_exit()
	await straight_fall()
	await cargo_drop(1)
	await cargo_drop(2)
	await weigh_and_unload()
	await low_belt_delivery()
	await ram_lockstep()
	await freight_handoff()
	await return_car_interlock()
	unload_current_scene()
	await ticks(3)
	print("Trunk and cargo well: ", errors, " failures")
	quit(int(errors > 0))
