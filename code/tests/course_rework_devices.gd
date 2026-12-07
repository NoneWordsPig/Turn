extends "res://tests/course_interlocks.gd"
## 从实际装货动作检查抛送、接收、两侧井闸与复位。

func freight_throw() -> void:
	var room = await open_scene("res://floors/03_storage/Storage08.tscn")
	var box = room.get_node("Surface/DispatchBox")
	var grate = room.get_node("Surface/ShaftGrate28/CollisionShape2D")
	var home: Vector2 = box.position
	check(not grate.disabled, "upper shaft starts shut")
	for actor in [room.a, room.b]:
		var inside: Transform2D = actor.global_transform
		inside.origin = room.to_global(Vector2(944, 42))
		check(actor.test_move(inside, Vector2.UP * 55), "shaft blocks outbound " + str(actor.name))
		inside.origin = room.to_global(Vector2(944, -35))
		check(not actor.test_move(inside, Vector2.DOWN * 40), "shaft admits a returning " + str(actor.name))
	await stand(room.a, 236, 416)
	await walk_to(room.a, 304)
	await ticks(6)
	check(room.flag_on("loaded") and box.position.x > home.x + 40, "A pushes the shared box onto the launcher")
	await stand(room.a, 656, 192)
	await tap("turn")
	await stand(room.b, 752, 256)
	await use_control()
	await ticks(65)
	check(room.flag_on("received") and box.position.y < home.y - 25, "the consignment lands on the raised receiving scale")
	check(grate.disabled and room.flag_on("delivered"), "the receiving tray unlocks the shaft")
	room.reset_local()
	await ticks(10)
	check(not grate.disabled and not room.flag_on("received") and box.position.distance_to(home) < 2, "reset returns the consignment and closes the shaft")

func freight_delivery() -> void:
	var room = await open_scene("res://floors/03_storage/StorageAnnex10.tscn")
	var box = room.get_node("Surface/FreightBox")
	var send = room.get_node("Surface/DispatchScale")
	var receive = room.get_node("Inner/ReceivingScale")
	var dispatch_hatch: Sprite2D = room.get_node("Surface/DispatchHatch")
	var receiving_hatch: Sprite2D = room.get_node("Inner/ReceivingHatch")
	check(dispatch_hatch.frame == 0 and receiving_hatch.frame == 0, "both hatch indicators are locked before acknowledgment")
	box.position = send.position + Vector2.UP * 8
	room.set_side(2)
	check(not room.a.visible and not dispatch_hatch.visible and not box.visible and receiving_hatch.visible,
		"the standalone room shows only the receiving side while the crate is at dispatch")
	await stand(room.b, receive.position.x, 448)
	room.local[&"ack"] = true
	await ticks(12)
	check(room.flag_on("ship") and room.world_of(box) == 1, "a blocked receiver leaves the consignment at dispatch")
	check(dispatch_hatch.frame == 2 and receiving_hatch.frame == 2, "both hatch indicators report the occupied receiver")
	await stand(room.b, 423, 448)
	await ticks(8)
	check(room.world_of(box) == 2 and room.flag_on("at_dock") and not room.flag_on("unloaded"), "the same box arrives, awaiting final weighing")
	check(box.visible, "the same crate becomes visible when it arrives on the receiving side")
	check(dispatch_hatch.frame == 1 and receiving_hatch.frame == 1, "clearing the transfer restores both ready indicators")
	await walk_to(room.b, 560)
	await ticks(8)
	check(room.flag_on("stowed") and room.flag_on("unloaded"), "B physically moves the delivered box to the final scale")
	room.reset_local()
	await ticks(8)
	check(room.world_of(box) == 1 and box.position.distance_to(box.origin) < 1 and not room.flag_on("unloaded"), "retry returns the same box to its dispatch room")
	check(dispatch_hatch.frame == 0 and receiving_hatch.frame == 0, "room reset locks both hatch indicators")

func suspension_jump() -> void:
	var room = await open_scene("res://floors/04_lab_return/LabReturnAnnex05.tscn")
	var field = room.get_node("Inner/SuspensionField")
	room.set_side(2)
	await stand(room.b, 592, 352)
	check(is_equal_approx(room.b.local_gravity(), room.b.gravity), "unpowered suspension field has ordinary gravity")
	# Isolate the field from its release circuit for the jump-height measurement.
	room.local[field.channel] = true
	await ticks(4)
	check(is_equal_approx(room.b.local_gravity(), 0.25 * room.b.gravity), "B enters the local low-gravity column")
	check(is_equal_approx(room.a.local_gravity(), room.a.gravity), "A retains ordinary gravity")
	var start_y: float = room.b.position.y
	var peak: float = start_y
	Input.action_press("jump")
	for frame in 65:
		await ticks(1)
		peak = minf(peak, room.b.position.y)
	Input.action_release("jump")
	check(start_y - peak > 110, "the suspension column lifts B beyond a normal jump")
	room.reset_local()
	await ticks(6)
	check(is_equal_approx(room.b.local_gravity(), room.b.gravity), "reset restores the original jump")

func run() -> void:
	await freight_throw()
	await freight_delivery()
	await suspension_jump()
	unload_current_scene()
	await ticks(4)
	print("Reworked route devices: ", errors, " failures")
	quit(int(errors > 0))
