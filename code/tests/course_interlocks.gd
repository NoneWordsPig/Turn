extends "res://tests/course_rooms.gd"
## Operate devices with real inputs. Position the actors at each test station
## to isolate hand contact, moving platforms, damage and departure conditions.

func stand(actor, x: float, feet: float) -> void:
	actor.position = Vector2(x,feet-20)
	actor.reset_motion()
	await ticks(10)

func use_control() -> void:
	await tap("interact")
	await ticks(32)

func test_basin() -> void:
	var room = await open_scene("res://floors/01_living/Living15.tscn")
	await tap("turn")
	await stand(room.b,500,510)
	await ticks(110)
	check(room.b.position.distance_to(room.get_node("Respawn/B").position)<32,"hot basin returns B to the shore")
	await tap("turn")
	await stand(room.a,800,448)
	Input.action_press("jump")
	await ticks(5)
	await tap("turn")
	Input.action_release("jump")
	check(room.side==1,"living floor requires a grounded handoff")
	await ticks(55)
	await use_control()
	await ticks(85)
	check(room.flag_on("water") and room.get_node("Inner/FireBasin").fill==1,"Surface inlet cools the entire Inner pool")
	await tap("turn")
	await stand(room.b,500,512)
	await ticks(35)
	check(absf(room.b.position.x-500)<5,"B can stand on the extinguished basin floor")
	await stand(room.b,224,448)
	await use_control()
	await ticks(3)
	check(room.flag_on("inspected") and room.get_node("Surface/PumpHatch/CollisionShape2D").disabled,"B opens A's discharge hatch")

func test_crane() -> void:
	var room = await open_scene("res://floors/03_storage/Storage10.tscn")
	var ferry = room.get_node("Surface/Elevator1")
	var lift = room.get_node("Surface/TransferHoist")
	var sensor = room.get_node("Surface/Detector3")
	var terrain: TileMapLayer = room.get_node("Surface/Terrain")
	var face: Vector2 = sensor.position + sensor.get_node("CollisionShape2D").position + sensor.face_offset
	var cell := terrain.local_to_map(face)
	check(face.is_equal_approx(terrain.map_to_local(cell)) and terrain.get_cell_source_id(cell) == -1
		and terrain.get_cell_source_id(cell + Vector2i.DOWN) >= 0, "the arrival sensor sits on the landing without clipping into it")
	await stand(room.a,320,429)
	await tap("turn")
	await stand(room.b,550,288)
	await use_control()
	check(not room.flag_on("hoist"),"second handle is locked before the cabin is reached")
	await stand(room.b,496,288)
	await use_control()
	await ticks(235)
	check(ferry.distance>375 and room.a.position.x>680,"B drives A across the loading pit")
	await tap("turn")
	await use_control()
	check(room.flag_on("cab_ready") and not room.flag_on("arrived"),"A enables the second handle while the exit stays locked")
	await walk_to(room.a,777)
	await tap("turn")
	await stand(room.b,550,288)
	await use_control()
	await ticks(105)
	check(lift.distance>125 and room.a.position.y<300 and room.flag_on("arrived"),"B hoists A to the high sensor")

func test_trip() -> void:
	var room = await open_scene("res://floors/04_lab_return/LabReturnAnnex08.tscn")
	await stand(room.a,272,448)
	await use_control()
	await ticks(45)
	check(room.flag_on("order_trip") and room.a.position.y>480,"wrong first button drops A to the return tunnel")
	await stand(room.a,400,320)
	await use_control()
	check(not room.flag_on("order_trip") and room.flag_on("labreturnannex08_key1"),"correct first button restores the grating")

func jump_envelope() -> void:
	var room = await open_scene("res://floors/04_lab_return/LabReturn02.tscn")
	var actor = room.a
	var first = room.get_node("Surface/Bridge3")
	var second = room.get_node("Surface/Bridge4")
	var terrain: TileMapLayer = room.get_node("Surface/Terrain")
	var handoff_lip := roundi(first.position.x / 32 + first.size_in_tiles.x)
	while terrain.get_cell_source_id(Vector2i(handoff_lip, 14)) >= 0:
		handoff_lip += 1
	var edge := handoff_lip * 32.0
	# Measure horizontal displacement until the character can no longer land
	# at launch height. Start running at full speed and sweep the dash frame.
	var farthest := 0.0
	for dash_frame in 50:
		await stand(actor,edge-14,448)
		actor.velocity.x = actor.run_speed
		Input.action_press("right")
		Input.action_press("jump")
		var origin: float = actor.position.x
		for f in 100:
			if f==dash_frame:
				Input.action_press("dash")
			if f==dash_frame+2:
				Input.action_release("dash")
			await ticks(1)
			if f>3 and actor.position.y>429:
				break
			farthest=maxf(farthest,actor.position.x-origin)
		for action in ["right","jump","dash"]:
			Input.action_release(action)
	# Include character width and maximum coyote runout for edge takeoff/landing.
	var box: RectangleShape2D = actor.get_node("CollisionShape2D").shape
	var allowance: float = box.size.x + actor.run_speed * actor.coyote_time
	var solid_lip := 0
	while terrain.get_cell_source_id(Vector2i(solid_lip,14))>=0:
		solid_lip+=1
	var far_lip := ceili(second.position.x/32.0)
	while terrain.get_cell_source_id(Vector2i(far_lip,14))<0:
		far_lip+=1
	var direct_gap: float = far_lip*32-edge
	check(direct_gap>farthest+allowance and second.position.x-solid_lip*32>farthest+allowance,"neither bank can bypass the bridge handoff")
	print("Level-height jump/dash sweep: ",snappedf(farthest,0.1)," px + ",snappedf(allowance,0.1)," edge allowance; handoff ledge to bank ",direct_gap," px")

func room_retry() -> void:
	var floor_node = await open_scene(FLOORS[2])
	var source = floor_node.get_node("StorageAnnex05")
	var neighbor = floor_node.get_node("Storage09")
	floor_node.place_at_entry(floor_node.a, source, source.get_node("Entries/Start"))
	floor_node.place_at_entry(floor_node.b, neighbor, neighbor.get_node("Entries/Start"))
	floor_node.select_side(1)
	await ticks(12)
	var parked: Vector2 = floor_node.b.global_position
	neighbor.write_flag(&"neighbor_stamp",true,true)
	source.write_flag(&"this_stamp",true,true)
	source.write_flag(&"shared_stamp",true,true)
	neighbor.write_flag(&"shared_stamp",true,true)
	source.write_flag(&"haul",true,false)
	await ticks(30)
	check(source.get_node("Surface/Carrier").distance>10,"carrier left home before death")
	source.respawn(floor_node.a)
	await ticks(85)
	check(not source.flag_on("this_stamp") and not source.flag_on("haul") and source.get_node("Surface/Carrier").distance==0,"death rolls back local and shared outputs and the moving carrier")
	check(neighbor.flag_on("neighbor_stamp") and neighbor.flag_on("shared_stamp") and floor_node.b.global_position.distance_to(parked)<1,"neighbor keeps its own flags and actor")

func run() -> void:
	await test_basin()
	await test_crane()
	await test_trip()
	await jump_envelope()
	await room_retry()
	unload_current_scene()
	await ticks(8)
	print("Course interlocks: ",errors," failures")
	quit(int(errors>0))
