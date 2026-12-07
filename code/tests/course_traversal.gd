extends SceneTree
## 实际操作通过每一处上下共边。每次从下房井底开始，登上上房地板，再走回井底。
const COURSE = preload("res://tests/course_rooms.gd")
var errors := 0
var checked := 0
var loops := 0

func _initialize() -> void:
	run.call_deferred()

func ticks(n: int) -> void:
	for i in n:
		await physics_frame

func release_controls() -> void:
	for action in ["left","right","jump"]:
		Input.action_release(action)

func check(value: bool, label: String) -> void:
	if not value:
		errors += 1
		push_error(label)

# Coordinates are tile columns and footing rows. Test both interlocks using
# player input from the F6 entry positions in the actual connected floor.
func landings(level, room, route: Array) -> bool:
	var actor = room.player
	for point in route:
		if level.residents[actor] != room:
			return true
		var goal := Vector2(point[0] * 32, point[1] * 32 - 20)
		if point[2]:
			Input.action_press("jump")
		for f in 145:
			if goal.y <= 12 and level.residents[actor] != room:
				release_controls()
				return true
			var at: Vector2 = room.to_local(actor.global_position)
			for action in ["left", "right"]:
				var toward := goal.x - at.x
				if (action == "left" and toward < -2) or (action == "right" and toward > 2):
					Input.action_press(action)
				else:
					Input.action_release(action)
			if f > 5 and actor.is_on_floor() and at.distance_to(goal) < 7:
				break
			await ticks(1)
		release_controls()
		await ticks(4)
		if room.to_local(actor.global_position).distance_to(goal) > 14:
			check(false, "%s %s landing %s reached %s" % [room.name, actor.name, goal, room.to_local(actor.global_position)])
			return false
	return true

func key(action: String) -> void:
	Input.action_press(action)
	await ticks(2)
	Input.action_release(action)
	await ticks(28 if action == "interact" else 3)

func relay_ascent(level, room, upper) -> void:
	level.end_room_pause()
	release_controls()
	for actor in [level.a, level.b]:
		level.place_at_entry(actor, room, room.get_node("Entries/Start"))
	level.select_side(1)
	await ticks(8)
	var crane: bool = room.name == &"StorageAnnex05"
	if not crane:
		await key("turn")
		if not await landings(level,room,[[20.5,14,0]]): return
		check(room.flag_on("ballast"), "B parks the counterweight on the plate")
		await key("turn")
	if not await landings(level,room,[[24.3,14,0],[23.1,12,1],[21.2,12,0],[20.1,10,1],[18.2,10,0],[17.1,8,1],[16.2,8,0]]): return
	if crane:
		if not await landings(level,room,[[15,8,0]]): return
	else:
		if not await landings(level,room,[[13.6,7,1]]): return
		await key("interact")
		check(room.flag_on("relay"),"A arms the upper return circuit")
	await key("turn")
	if crane:
		if not await landings(level,room,[[24.3,14,0],[23,12,1],[22.2,12,0],[20.8,10,1],[19.2,10,0],[17.7,8,1],[16.5,8,0]]): return
		await key("interact")
		await ticks(120)
		check(room.flag_on("docked"),"B ferries A into the opposite docking sensor")
		await key("turn")
		await key("interact")
		check(room.flag_on("pin"), "A removes the pin from the docked car")
		if not await landings(level,room,[[6.9,8,0]]): return
		await key("interact")
		check(room.flag_on("socketed") and not room.flag_on("hoist"), "A seats the pin on the vertical rail")
		await key("turn")
		if not await landings(level,room,[[14.6,6,1],[13.1,6,0],[11.6,4,1],[10.2,4,0],[8.6,3,1],[7.6,3,0]]): return
		await key("interact")
		check(not room.flag_on("hoist"), "the returning empty car still occupies the horizontal rail")
		await ticks(275)
		check(room.flag_on("hoist") and room.flag_on("carrier_home"),"the hoist runs after the empty car reaches its berth")
	else:
		if not await landings(level,room,[[19.4,12.875,1],[16.8,13,1],[14.8,12,1],[13.2,12,0],[11.5,10,1],[10.2,10,0],[8.5,8,1],[8.7,8,0],[10.4,6,1],[11.5,6,0]]): return
		await key("interact")
		check(room.flag_on("raised"),"B doubles back onto the upper switch")
	await key("turn")
	if crane:
		if not await landings(level,room,[[3.2,2,0],[2.6,1,1]]): return
	else:
		if not await landings(level,room,[[11.6,5,1],[10.2,5,0],[8.5,3,1],[7.2,3,0],[6,2,1],[3.2,2,0],[2.6,1,1]]): return
	if level.residents[level.a] == room and not await landings(level,room,[[2.5,0,1]]): return
	# Climb the far lip with the existing footholds or short rope in the upper room.
	Input.action_press("jump")
	for f in 150:
		if level.a.global_position.y + 20 < upper.global_position.y + 445:
			Input.action_press("right")
		if level.a.global_position.x > room.global_position.x + 150:
			break
		await ticks(1)
	release_controls()
	await ticks(30)
	check(level.residents[level.a] == upper and level.a.is_on_floor(), "emerge in upper room from " + str(room.name))
	await landings(level,room,[[4.4,-4,0]])
	Input.action_press("left")
	for frame in 60:
		if room.to_local(level.a.global_position).x <= 108:
			break
		await ticks(1)
	Input.action_release("left")
	await ticks(125)
	check(level.residents[level.a] == room, "drop back into " + str(room.name))
	checked += 1

func walk_slope(level, room, left: bool) -> bool:
	# From the entrance at the foot of the slope, follow the room diagonally.
	var pads := [[26.5,14],[23.5,12],[20.5,10],[17.5,8],[14.5,6],[11.5,5],[8.5,4],[5.4,3],[3.4,3],[2.8,2],[1.7,1]]
	var actor = level.a
	for index in pads.size():
		var x: float = pads[index][0] if left else 32.0-pads[index][0]
		var target: Vector2 = room.to_global(Vector2(x*32, pads[index][1]*32-20))
		if index==0:
			actor.global_position = target-Vector2(0,2)
			level.previous_positions[actor] = actor.global_position
			await ticks(6)
		elif pads[index][1] < pads[index-1][1]:
			Input.action_press("jump")
		for frame in 115:
			var dx: float = target.x - actor.global_position.x
			for direction in ["left","right"]:
				if (direction=="left" and dx < -2) or (direction=="right" and dx>2):
					Input.action_press(direction)
				else:
					Input.action_release(direction)
			if frame>5 and actor.is_on_floor() and actor.global_position.distance_to(target)<7:
				break
			await ticks(1)
		release_controls()
		await ticks(3)
		if level.residents[actor] != room and index >= pads.size() - 2:
			return true
		if actor.global_position.distance_to(target)>18:
			check(false,"%s slope landing %d at %s" % [room.name,index,room.to_local(actor.global_position)])
			return false
	return true

func cross(level, lower, upper) -> void:
	# Exercise the return trip after the local puzzle has been cleared.
	for chamber in [lower, upper]:
		if chamber.has_node("Surface/PassageOpenCircuit"):
			chamber.local[&"passage_open"] = true
	if lower.name in [&"StorageAnnex05", &"LabReturn13"]:
		await relay_ascent(level, lower, upper)
		return
	if upper.name == &"Living15":
		upper.write_flag(&"inspected", true, false)
	var actor = level.a
	var floor_y: float = upper.position.y + 448
	var open_cols: Array[int] = []
	for x in range(int(lower.bounds.size.x / 32)):
		if lower.get_node("Surface/Terrain").get_cell_source_id(Vector2i(x,0)) == -1 and upper.get_node("Surface/Terrain").get_cell_source_id(Vector2i(x,17)) == -1:
			open_cols.append(x)
	if upper.has_node("Surface/SurfaceTransferHatch"):
		var hatch = upper.get_node("Surface/SurfaceTransferHatch")
		var start_col := floori(hatch.position.x / 32)
		for x in range(start_col, start_col + int(hatch.size_in_tiles.x)):
			check(open_cols.has(x), "interior transfer hatch has a continuous shaft")
			open_cols.erase(x)
	if open_cols.size() != 3:
		check(false, lower.name + " has no three-cell landing")
		return
	var center: float = (open_cols[1] + 0.5) * 32
	var inward := 1 if center < lower.bounds.size.x/2 else -1
	var shaft_x: float = lower.position.x + center
	var fixture = null
	var shuttle = null
	for node in lower.get_node("Surface").get_children():
		if node.get("lift_speed") != null and absf(node.position.x-center) < 2:
			fixture = node
		if node.get("shuttle") == true and absf(node.home.x+32-center)<=16:
			shuttle = node
	var stair := fixture == null
	var ladder: bool = not stair and fixture.style == 1
	release_controls()
	level.end_room_pause()
	level.place_at_entry(level.b,lower,lower.get_node("Entries/Start"))
	level.place_at_entry(actor,lower,lower.get_node("Entries/Start"))
	level.select_side(1)
	actor.global_position = Vector2(shaft_x - (16 * inward if stair else 0),lower.position.y+426)
	if shuttle:
		# The circuit itself has a separate locked-state check. Exercise the physical
		# shaft here after its call signal, for the entire return journey.
		shuttle.channel = &""
		# Park at the dock clear of the car's descending path.
		actor.global_position = lower.to_global(lower.get_node("Respawn/A").position)
		for frame in 700:
			if shuttle.distance<1 and not shuttle.powered:
				break
			await ticks(1)
		actor.global_position = shuttle.global_position + Vector2(32,-22)
	level.previous_positions[actor] = actor.global_position
	await ticks(6)
	if lower.name == &"LabReturn08":
		level.place_at_entry(actor,lower,lower.get_node("Entries/Start"))
		await ticks(8)
		await key("interact")
		check(lower.flag_on("climb_ready"), "A unfolds B's inspection span")
		await key("turn")
		if not await landings(level,lower,[[25.8,14,0],[23.5,12,1],[20.5,10,1],[19.6,9,1],[18.4,8,1],[18.5,6,1],[19.3,6,0],[22,4,1]]):
			return
		await key("interact")
		await ticks(90)
		check(lower.flag_on("ridge_valve"),"B cools A's upper switchback from the ridge")
		await key("turn")
	if lower.name in [&"Living08",&"LabReturn08"]:
		if not await walk_slope(level,lower,inward==1):
			return
	var action := "right" if inward > 0 else "left"
	var descending := "left" if inward > 0 else "right"
	var at_lip := false
	var rope_above: bool = upper.get_node("Surface").get_children().any(func(node):
		return node.get("ladder_tiles") == 5 and absf(node.position.x - center) < 2 and node.position.y > 400)
	for frame in 700:
		var at_upper_rope: bool = rope_above and level.residents[actor] == upper and absf(actor.global_position.x - shaft_x) < 30
		if at_upper_rope:
			Input.action_press("jump")
			at_lip = at_lip or actor.global_position.y+20 < floor_y-5
		elif stair:
			if actor.is_on_floor() and actor.global_position.y+20 <= floor_y+1:
				at_lip = true
			if actor.is_on_floor() and not Input.is_action_pressed("jump") and (not shuttle or at_lip):
				Input.action_press("jump")
			elif Input.is_action_pressed("jump") and not actor.is_on_floor() and actor.velocity.y >= 0:
				Input.action_release("jump")
		elif frame == 0:
			Input.action_press("jump")
		if at_lip or (not stair and actor.global_position.y + 20 < floor_y - 3):
			Input.action_press(action)
			if (actor.global_position.x-shaft_x)*inward > 62:
				break
		await ticks(1)
	release_controls()
	await ticks(44)
	var landed: bool = level.residents[actor] == upper and actor.global_position.y+20 < floor_y+4 and absf(actor.velocity.y)<1
	check(landed, "%s -> %s ascent (%s) ended at %s" % [lower.name,upper.name,"steps" if stair else ("ladder" if ladder else "spring"),lower.to_local(actor.global_position)])
	if not landed:
		return
	Input.action_press(descending)
	var drop_offset := -12 if shuttle else 24
	if lower.name == &"StorageAnnex11":
		# Drop down the open cell between the two staggered lip ledges.
		drop_offset = 5
	for frame in 90:
		if (actor.global_position.x-shaft_x)*inward <= drop_offset:
			break
		await ticks(1)
	release_controls()
	if lower.name in [&"Living08",&"LabReturn08"]:
		for frame in 150:
			if level.residents[actor] == lower and actor.is_on_floor():
				break
			await ticks(1)
		Input.action_press(action)
		for frame in 350:
			if (actor.global_position.x-shaft_x)*inward > 735:
				break
			await ticks(1)
		release_controls()
		await ticks(60)
		check(level.residents[actor] == lower and actor.is_on_floor() and lower.to_local(actor.global_position).y>377, "walk down the diagonal " + str(lower.name))
		checked += 1
		return
	# A returning player can arrive as the car departs and wait for its next trip.
	for frame in (1300 if shuttle else 145):
		await ticks(1)
		if level.residents[actor] == lower and actor.is_on_floor() and actor.global_position.y+20-lower.position.y >= (415 if shuttle else 444):
			break
	var low: float = actor.global_position.y+20-lower.position.y
	if low < (415 if shuttle else 444):
		for hit in actor.get_slide_collision_count():
			var contact = actor.get_slide_collision(hit)
			print("Return footing ",lower.name," ",contact.get_collider().get_path()," ",lower.to_local(contact.get_position()))
	check(level.residents[actor] == lower and actor.is_on_floor() and low>=(415 if shuttle else 444) and low<=452, "%s descent from %s ended at %s" % [lower.name,upper.name,lower.to_local(actor.global_position)])
	checked += 1

func position_actor(level, chamber, point: Vector2) -> void:
	release_controls()
	level.end_room_pause()
	level.place_at_entry(level.a,chamber,chamber.get_node("Entries/Start"))
	level.select_side(1)
	level.a.global_position = chamber.to_global(point)
	level.previous_positions[level.a] = level.a.global_position

func dash_across(level, chamber, forward: bool) -> void:
	var width: float = chamber.bounds.size.x
	var x := width - 56.0 if forward else 56.0
	position_actor(level,chamber,Vector2(x,350))
	var action := "right" if forward else "left"
	Input.action_press(action)
	await ticks(3)
	Input.action_press("dash")
	await ticks(2)
	Input.action_release("dash")
	await ticks(28)
	release_controls()

func check_side_passages(level) -> void:
	for source in level.rooms:
		for device in source.get_node("Surface").get_children():
			var key = device.get("channel") if device.is_in_group("receivers") else device.get("disabled_by")
			if key == null or not str(key).begins_with("bypass_"):
				continue
			var destination
			for next in level.rooms:
				if next.position == source.position+Vector2(source.bounds.size.x,0):
					destination = next
			check(destination != null, "side passage has no neighbor " + source.name)
			if not destination:
				continue
			var timed: bool = device.is_in_group("hazards")
			if timed:
				# From the approach ledge the moving teeth are visible. Cross as they descend.
				position_actor(level,source,source.get_node("Respawn/A").position)
				for frame in ceili(device.period * 60) + 2:
					var phase := fposmod(float(device.elapsed), float(device.period)) / float(device.period)
					if phase >= 0.32 and phase <= 0.40:
						break
					await ticks(1)
			await dash_across(level,source,true)
			check((level.residents[level.a] == destination) == timed, source.name + " first visit to the side passage")
			var controls = destination.devices.filter(func(n): return n.get("flag") == key and n.is_in_group("stations"))
			check(controls.size()==1, "missing return control " + destination.name)
			if controls.size()!=1:
				continue
			var button = controls[0]
			position_actor(level,destination,button.position+Vector2(-10,-20))
			await ticks(3)
			Input.action_press("interact")
			await ticks(2)
			Input.action_release("interact")
			await ticks(18)
			check(source.flag_on(key), destination.name + " failed to release side passage")
			await dash_across(level,destination,false)
			check(level.residents[level.a] == source, "blocked return from " + destination.name)
			loops += 1

func run() -> void:
	for path in COURSE.FLOORS:
		change_scene_to_file(path)
		await scene_changed
		var level = current_scene
		await ticks(5)
		# Isolate each pair's devices like an F6 test, with the real level and camera handling the seam.
		for lower in level.rooms:
			if not OS.get_cmdline_user_args().is_empty() and not OS.get_cmdline_user_args().has(str(lower.name)):
				continue
			for upper in level.rooms:
				if lower.position.x != upper.position.x or lower.position.y != upper.position.y + upper.bounds.size.y:
					continue
				var original: Array = level.rooms
				level.rooms = [lower,upper]
				await cross(level,lower,upper)
				level.rooms = original
		await check_side_passages(level)
		print("Checked passages through ", path)
	unload_current_scene()
	await ticks(3)
	print("Vertical return trips: ", checked, ", side passages: ", loops, ", failures: ", errors)
	quit(int(errors>0))
