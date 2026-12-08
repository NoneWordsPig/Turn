extends SceneTree
## 校验主菜单上的实房、回访地形和双角色换桥的流程。
const FLOORS := [
	"res://floors/01_living/Living.tscn", "res://floors/02_lab/Lab.tscn",
	"res://floors/03_storage/Storage.tscn", "res://floors/04_lab_return/LabReturn.tscn"
]
var errors := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	if not ok:
		errors += 1
		push_error(label)

func ticks(count: int) -> void:
	for _i in count:
		await physics_frame

func tap(action: String) -> void:
	Input.action_press(action)
	await ticks(2)
	Input.action_release(action)
	await ticks(2)

func walk_to(actor, x: float) -> void:
	Input.action_press("right")
	for _i in 520:
		if actor.position.x >= x:
			break
		await ticks(1)
	Input.action_release("right")
	check(actor.position.x >= x, "walk to %s from current position %s" % [x, actor.position])

func open_scene(path: String):
	if has_meta("turn_run"):
		remove_meta("turn_run")
	change_scene_to_file(path)
	await scene_changed
	await ticks(8)
	return current_scene

func first_lessons() -> void:
	var room = await open_scene("res://floors/01_living/LivingStart.tscn")
	check(room.status.visible and room.status.text.contains(room.Bindings.hint("jump")), "spawn shows the bound jump key")
	await walk_to(room.a, 179)
	check(room.status.text.contains(room.Bindings.hint("interact")) and room.status.text.contains("培养舱床头卡"), "nearby record takes priority over movement lessons")
	room = await open_scene("res://floors/01_living/Living10.tscn")
	check(room.status.visible and room.status.text.contains(room.Bindings.hint("dash")) and room.status.text.contains("裂隙砖"), "cracked wall shows the bound dash key")
	room = await open_scene("res://floors/01_living/Living12.tscn")
	await tap("turn")
	check(room.side == 1, "living world stays locked before the token")
	await walk_to(room.a, 181)
	await tap("interact")
	var previous_device: bool = room.Bindings.using_pad
	for pad in [false, true]:
		room.Bindings.using_pad = pad
		await ticks(2)
		check(room.status.visible and room.status.text.contains(room.Bindings.hint("turn")) and room.status.text.contains("里侧"), "token shows handoff for the current input device")
	room.Bindings.using_pad = previous_device
	await tap("turn")
	check(room.status.text.contains(room.Bindings.hint("interact")), "handoff reveals the nearby lever prompt")
	await tap("interact")
	await ticks(12)
	check(room.side == 2 and room.flag_on("paired") and room.flag_on("c2"), "standing handoff opens the first remote gate")
	room = await open_scene("res://floors/02_lab/Lab02.tscn")
	await walk_to(room.a, 282)
	check(not room.flag_on("c1"), "misaligned mirror keeps the receiver dark")
	await tap("interact")
	check(room.flag_on("c1"), "rotating the mirror lights the upper receiver")
	await walk_to(room.a, 645)
	room = await open_scene("res://floors/03_storage/Storage01.tscn")
	await walk_to(room.a, 292)
	await ticks(5)
	check(room.flag_on("c1"), "pushing the crate depresses the scale")
	Input.action_press("jump")
	Input.action_press("right")
	await ticks(45)
	Input.action_release("jump")
	Input.action_release("right")
	await walk_to(room.a, 624)
	check(room.flag_on("c1"), "crate holds the gate after the player leaves")

## 隔离可移动的遮挡物，验证固定地形允许每个接收器在某个镜面组合下被照亮。
func fixed_optical_paths(room) -> void:
	var optics: Array = room.devices.filter(func(obj): return obj.is_in_group("optics"))
	if optics.is_empty():
		return
	room.set_physics_process(false)
	for obj in room.devices:
		if obj.is_in_group("crates") or obj.is_in_group("receivers") or obj.is_in_group("breakables"):
			obj.collision_layer = 0
	await ticks(2)
	var mirrors := optics.filter(func(obj): return obj.can_use())
	var sensors := optics.filter(func(obj): return obj.kind == 3 and not obj.neighbor_feed)
	var reached := {}
	var simultaneous := false
	for pattern in range(1 << mirrors.size()):
		for i in mirrors.size():
			mirrors[i].slash = (pattern & (1 << i)) != 0
		room.cast_beams()
		if sensors.all(func(sensor): return sensor.lit):
			simultaneous = true
		for sensor in sensors:
			if sensor.lit:
				reached[sensor] = true
			sensor.lit = false
	for sensor in sensors:
		check(reached.has(sensor), "%s fixed geometry blocks %s" % [room.scene_file_path,sensor.name])
	if optics.filter(func(obj): return obj.kind == 1).size() >= 16:
		check(simultaneous, room.title + " has no simultaneous solution for the mirror maze")

func coupled_rooms() -> void:
	var lab = await open_scene(FLOORS[1])
	var sender = lab.get_node("Lab11")
	var receiver = lab.get_node("Lab12")
	var mirror = sender.get_node("Surface/LaserMirror31")
	lab.place_at_entry(lab.a,sender,sender.get_node("Entries/Start"))
	lab.select_side(1)
	lab.a.global_position = mirror.global_position + Vector2(-18,0)
	lab.previous_positions[lab.a] = lab.a.global_position
	check(not receiver.flag_on("neighbor_ray"), "neighbor circuit starts dark")
	await tap("interact")
	await ticks(5)
	check(receiver.flag_on("neighbor_ray"), "turning the outgoing mirror lights the adjacent room")
	await tap("interact")
	await ticks(5)
	check(not receiver.flag_on("neighbor_ray"), "interrupting the beam closes the adjacent circuit")
	var room = await open_scene("res://floors/04_lab_return/LabReturnAnnex08.tscn")
	var recipe = room.preview_map.recipes[0]
	var buttons := {}
	for obj in room.devices:
		if obj.is_in_group("stations") and obj.kind == 5:
			buttons[str(obj.flag)] = obj
	var wrong_order := [recipe.items[0],recipe.items[2]]
	for key in wrong_order + Array(recipe.items):
		var button = buttons[key]
		room.set_side(room.world_of(button))
		room.player.global_position = button.global_position + Vector2(0,-20)
		room.player.reset_motion()
		await ticks(4)
		await tap("interact")
		await ticks(18)
		if key == wrong_order[1] and not room.flag_on(recipe.items[1]):
			check(not room.flag_on(recipe.items[0]), "wrong button must clear the first terrace")
	check(room.flag_on(recipe.output), "four terrace buttons unlock in the pillar order")

func floor_exits(from_title := false) -> void:
	var session = root.get_node("GameSession")
	var directory := "res://.godot/course-test-%d" % OS.get_process_id()
	var previous_directory: String = session.data_directory
	var films := ["late_hand.ogv", "identity.ogv", "three_am.ogv"]
	var floor_node
	if from_title:
		DirAccess.make_dir_recursive_absolute(directory)
		session.data_directory = directory
		check(session.launch(1, true) == OK, "launch the course from a new slot")
		await scene_changed
		floor_node = current_scene
		check(paused and floor_node.memory.scene_index == 0, "new slot plays the opening")
		check(floor_node.memory.film.stream == floor_node.memory.OPENING, "opening plays the eye animation")
		var blackout = root.get_node("RespawnFade")
		var saw_black := false
		for frame in 360:
			await ticks(1)
			saw_black = saw_black or (blackout.visible and blackout.get_node("Black").color.a > 0.99)
			if not paused and not blackout.visible:
				break
		check(saw_black and not blackout.visible, "opening fades through black into the room")
		check(not paused, "opening releases gameplay")
	else:
		floor_node = await open_scene(FLOORS[0])
	for i in FLOORS.size():
		check(floor_node.scene_file_path == FLOORS[i], "arrived at real floor %d" % (i+1))
		var last
		for room in floor_node.rooms:
			if not room.floor_doors.is_empty():
				last = room
				break
		var actor = floor_node.a
		var exit_device = last.floor_doors[0]
		floor_node.residents[actor] = last
		floor_node.select_side(1)
		actor.global_position = exit_device.global_position + Vector2(-42,-20)
		floor_node.previous_positions[actor] = actor.global_position
		Input.action_press("right")
		await ticks(22)
		Input.action_release("right")
		if i < 3:
			if from_title:
				var stream: VideoStream = floor_node.memory.film.stream
				check(paused and stream != null and stream.resource_path.get_file() == films[i], "correct film at floor %d" % (i+1))
				check(session.read_slot(1).level == FLOORS[i], "checkpoint stays on source floor during the film")
				floor_node.memory.film.stream_position = 1.0
				await tap("skip_cutscene")
				await ticks(65)
			floor_node = current_scene
			if floor_node.scene_file_path != FLOORS[i+1]:
				check(false, "placed exit failed at floor %d" % (i+1))
				return
		else:
			if from_title:
				check(floor_node.completed and paused and floor_node.memory.scene_index == 4, "walking into the departure door plays the ending")
				var memory = floor_node.memory
				check(memory.film.stream.resource_path == "res://assets/narrative/ending.ogv", "the departure door plays the ending film")
				var score: AudioStreamPlayer = memory.ending_music
				check(score.playing and score.stream.resource_path.ends_with("Beneath_the_Wooden_Bough.mp3"), "the main route starts the ending music")
				var blackout = root.get_node("RespawnFade")
				var shade: ColorRect = blackout.get_node("Black")
				var black_frames := 0
				var saw_title_reveal := false
				for frame in 60 * 60:
					await ticks(1)
					if blackout.visible and is_equal_approx(shade.color.a, 1.0):
						black_frames += 1
					if current_scene and current_scene.scene_file_path == session.MENU_SCENE:
						if not blackout.visible:
							break
						saw_title_reveal = saw_title_reveal or (shade.color.a > 0.0 and shade.color.a < 1.0)
				check(absi(black_frames - 90) <= 2, "the natural ending holds black for 1.5 seconds")
				check(saw_title_reveal and not blackout.visible, "the title gradually appears after the black hold")
				check(not is_instance_valid(score), "the ending music leaves with the film")
			check(current_scene.scene_file_path == "res://main_menu/MainMenu.tscn", "finish returns to title")
	if from_title:
		check(session.read_slot(1).level == FLOORS.back(), "final floor saved")
		session.data_directory = previous_directory
		DirAccess.remove_absolute(directory.path_join("slot_1.cfg"))
		DirAccess.remove_absolute(directory)

func revisited_routes() -> void:
	var room = await open_scene("res://floors/04_lab_return/LabReturn07.tscn")
	await walk_to(room.a, 382)
	await tap("turn")
	await walk_to(room.b, 215)
	await tap("interact")
	await ticks(160)
	check(room.a.position.x > 595 and room.a.is_on_floor(), "old bridge trench carries A on B's ferry")
	await tap("turn")
	await walk_to(room.a, 680)
	room = await open_scene("res://floors/04_lab_return/LabReturn12.tscn")
	await tap("turn")
	await walk_to(room.b, 110)
	Input.action_press("right")
	for step in 3:
		Input.action_press("jump")
		await ticks(36)
		Input.action_release("jump")
		await ticks(12)
	Input.action_release("right")
	await walk_to(room.b, 630)
	await ticks(14)
	await tap("interact")
	await ticks(12)
	check(room.flag_on("c1"), "B reaches the stair button at %s" % room.b.position)
	await walk_to(room.b, 1176)
	await tap("turn")
	await walk_to(room.a, 520)
	check(room.a.is_on_floor() and absf(room.a.position.y - 428) < 2, "the rebuilt approach is level across both former recesses")
	await walk_to(room.a, 982)
	await tap("interact")
	check(room.flag_on("c2"), "revisited mirror opens the first gate")
	await walk_to(room.a, 1180)
	await tap("turn")
	await tap("interact")
	await ticks(12)
	check(not room.flag_on("c2") and room.flag_on("c2b"), "B's shutter breaks the beam behind A")
	await tap("turn")
	await walk_to(room.a, 1340)

## Compare room interiors without artwork, objects, or the standard shaft fixtures.
## Read rows in both directions so a horizontally reflected copy is also reported.
func terrain_signature(room, side_name: String) -> String:
	var terrain: TileMapLayer = room.get_node(side_name + "/Terrain")
	var tile_size := Vector2(terrain.tile_set.tile_size)
	var rect := Rect2i(Vector2i(room.bounds.position / tile_size), Vector2i(room.bounds.size / tile_size))
	var rows := PackedStringArray()
	var reflected := PackedStringArray()
	for y in range(rect.position.y + 1, rect.end.y - 1):
		var row := ""
		for x in range(rect.position.x + 5, rect.end.x - 5):
			row += "#" if terrain.get_cell_source_id(Vector2i(x,y)) >= 0 else "."
		rows.append(row)
		reflected.append(row.reverse())
	var direct := "\n".join(rows)
	var reverse_key := "\n".join(reflected)
	return direct if direct < reverse_key else reverse_key

func check_floor_terrain(rooms: Array, check_each_world: bool) -> void:
	var paired := {}
	var individual := {}
	for room in rooms:
		var sides := PackedStringArray()
		for side_name in ["Surface", "Inner"]:
			var signature := terrain_signature(room, side_name)
			sides.append(signature)
			if check_each_world:
				var key: String = side_name + signature
				check(not individual.has(key), "%s repeats %s in %s" % [room.name, individual.get(key, ""), side_name])
				individual[key] = room.name
		var pair := "|".join(sides)
		check(not paired.has(pair), "%s repeats both worlds of %s" % [room.name, paired.get(pair, "")])
		paired[pair] = room.name

# Revisited laboratories retain their shell and landmarks around the authored
# door jambs, flooring and service decks.
func renovated_surface(number: int, cell: Vector2i) -> bool:
	match number:
		2:
			return (cell.x == 18 or (cell.y >= 14 and (cell.x in range(12, 15) or cell.x in range(20, 23)))
				or (cell.y == 13 and cell.x in [22, 23]) or (cell.y == 12 and cell.x in range(24, 29)))
		8:
			return (cell.x == 41 or (cell.y >= 14 and (cell.x in range(26, 29) or cell.x in range(35, 37)))
				or (cell.y in range(14, 17) and cell.x in range(8, 15)))
		15:
			return cell.x in [17, 18] or (cell.y in [14, 15] and (cell.x in range(13, 16) or cell.x in [21, 22]))
		18:
			return cell.x == 40 or (cell.y in range(12, 17) and (cell.x in range(23, 27) or cell.x in range(34, 38)))
	return false

func read_archives(room, found: Dictionary) -> void:
	for note in room.devices:
		if not note.is_in_group("stations") or note.kind != 3 or not str(note.flag).begins_with("L"):
			continue
		check(not found.has(note.flag), "unique archive " + str(note.flag))
		found[note.flag] = true
		room.set_side(room.world_of(note))
		room.player.global_position = note.global_position + Vector2.UP * 20
		room.player.reset_motion()
		await ticks(24)
		check(room.player.is_on_floor() and room.nearest() == note, "safe reading position for " + str(note.flag))
		await tap("interact")
		var reader = room.get_node("HUD/Reader")
		if note.additional_record_flag:
			check(room.flag_on(note.additional_record_flag), "companion archive registered")
			found[note.additional_record_flag] = true
		check(reader.visible and reader.content == note.caption + "\n\n" + note.body, "read " + str(note.flag))
		await tap("interact")
		check(not reader.visible, "close " + str(note.flag))

func run() -> void:
	var total := 0
	var single_rooms := PackedStringArray()
	for floor_index in FLOORS.size():
		var floor_node = load(FLOORS[floor_index]).instantiate()
		var rooms: Array = floor_node.get_children().filter(func(n): return n.has_method("set_side"))
		check_floor_terrain(rooms, floor_index in [0, 3])
		var footprints := {}
		var vertical := 0
		var doors := 0
		var endings := 0
		for room in rooms:
			single_rooms.append(room.scene_file_path)
			var rect := Rect2(room.position + room.bounds.position, room.bounds.size)
			for other: Rect2 in footprints:
				check(not rect.intersects(other), "overlapping rooms near " + room.title)
				if rect.position.x == other.position.x and (rect.end.y == other.position.y or other.end.y == rect.position.y):
					var upper = room if rect.position.y < other.position.y else footprints[other]
					var lower = footprints[other] if upper == room else room
					for side_name in ["Surface", "Inner"]:
						var cap = lower.get_node(side_name + "/Terrain")
						var floor_tiles = upper.get_node(side_name + "/Terrain")
						var opening := 0
						for col in range(ceili(rect.size.x/32)):
							if cap.get_cell_source_id(Vector2i(col,0)) != -1:
								continue
							var clear := true
							for row in range(14,18):
								clear = clear and floor_tiles.get_cell_source_id(Vector2i(col,row)) == -1
							opening += int(clear)
						check(opening >= 3, "blocked shaft " + upper.title)
					vertical += 1
			footprints[rect] = room
			check(room.preview_map == floor_node.map, room.title + " standalone map mismatch")
			check(room.get_node("Respawn").get_child_count() == 2, room.title + " respawn pair")
			for node in room.get_node("Surface").get_children():
				if node.is_in_group("floor_doors"):
					doors += 1
				if node.is_in_group("ending_doors"):
					endings += 1
		check(rooms.size() == (15 if floor_index == 3 else 20) and rooms.front().scene_file_path == floor_node.map.first_room, "playable rooms and correct floor entry")
		check(vertical >= 6, "floor lacks vertical circulation")
		check(doors == 1 and endings == int(floor_index == 3), "missing end of floor")
		total += rooms.size()
		floor_node.free()
	for pair in [[2,3], [4,7], [8,12], [15,17], [18,22]]:
		var lab = load("res://floors/02_lab/Lab%02d.tscn" % pair[0]).instantiate()
		var revisit = load("res://floors/04_lab_return/LabReturn%02d.tscn" % pair[1]).instantiate()
		check(lab.bounds == revisit.bounds, "revisited room size")
		for path in ["Surface/Terrain", "Inner/Terrain"]:
			var original: Array = lab.get_node(path).get_used_cells()
			var returned: Array = revisit.get_node(path).get_used_cells()
			var footprint := {}
			for cell in original + returned:
				if path != "Surface/Terrain" or not renovated_surface(pair[0], cell):
					footprint[cell] = true
			var same := 0
			for cell in original:
				if footprint.has(cell) and revisit.get_node(path).get_cell_source_id(cell) == lab.get_node(path).get_cell_source_id(cell) and revisit.get_node(path).get_cell_atlas_coords(cell) == lab.get_node(path).get_cell_atlas_coords(cell):
					same += 1
			check(same >= 0.95 * footprint.size(), "revisit keeps the lab structure around renovated areas %s %s" % [pair,path])
		lab.free()
		revisit.free()
	print("Checked ", total, " rooms and five pairs of revisited layouts")
	var found := {}
	for path in single_rooms:
		var single = await open_scene(path)
		for actor in [single.a, single.b]:
			actor.global_position = single.get_node("Respawn").get_node(str(actor.name)).global_position
			actor.reset_motion()
		await ticks(70)
		check(single.a.is_on_floor() and single.b.is_on_floor() and not paused, "unsafe solo respawn in " + path)
		await read_archives(single, found)
		await fixed_optical_paths(single)
	var expected := [7, 9, 7, 8]
	for floor_index in expected.size():
		for index in expected[floor_index]:
			check(found.has("L%d_%02d" % [floor_index + 1, index + 1]), "complete archive set")
	check(found.size() == 31, "31 distinct archive flags including the old letter")
	print("Checked solo respawns in ", single_rooms.size(), " rooms")
	await first_lessons()
	var room = await open_scene("res://floors/04_lab_return/LabReturn02.tscn")
	await switch_bridges(room)
	Input.action_press("left")
	await ticks(30)
	Input.action_release("left")
	await ticks(100)
	check(room.a.is_on_floor() and room.a.position.x < 128, "falling returns A to the start bank")
	check(not room.flag_on("c1") and not room.get_node("Surface/Bridge3/CollisionShape2D").disabled, "falling restores the first bridge for another try")
	await bridge_handoff(room)
	var level = await open_scene(FLOORS[3])
	room = level.get_node("LabReturn02")
	for actor in [level.a, level.b]:
		level.place_at_entry(actor, room, room.get_node("Entries/Start"))
	level.select_side(1)
	await ticks(8)
	await bridge_handoff(room)
	await walk_to(level.a, room.global_position.x + room.bounds.end.x + 24)
	check(level.residents[level.a] == level.get_node("LabReturn03"), "A can continue into the next room")
	await revisited_routes()
	await coupled_rooms()
	await floor_exits()
	await floor_exits(true)
	unload_current_scene()
	await ticks(12)
	print("Course checks: ", errors, " failures")
	quit(1 if errors else 0)

func switch_bridges(room) -> void:
	var offset: float = room.global_position.x
	await tap("turn")
	await walk_to(room.b, offset + 250)
	await tap("interact")
	await ticks(24)
	check(not room.flag_on("c1"), "B cannot switch the bridges while A is on the starting bank")
	await tap("turn")
	await walk_to(room.a, offset + 108)
	Input.action_press("right")
	Input.action_press("jump")
	await ticks(48)
	Input.action_release("jump")
	check(room.a.is_on_floor() and room.to_local(room.a.global_position).x > 192, "first jump lands on the initial bridge")
	await walk_to(room.a, offset + 305)
	await ticks(35)
	check(room.a.is_on_floor() and room.flag_on("handoff_ready"), "A can wait on the handoff ledge")
	await tap("turn")
	await tap("interact")
	await ticks(80)
	check(room.flag_on("c1") and room.a.is_on_floor(), "B switches bridges while A waits safely")
	check(room.get_node("Surface/Bridge3/CollisionShape2D").disabled, "the original bridge retracts")
	check(not room.get_node("Surface/Bridge4/CollisionShape2D").disabled, "the forward bridge stays extended")
	await tap("turn")

func bridge_handoff(room) -> void:
	await switch_bridges(room)
	var offset: float = room.global_position.x
	await walk_to(room.a, offset + 338)
	Input.action_press("right")
	Input.action_press("jump")
	await ticks(18)
	await tap("dash")
	await ticks(26)
	Input.action_release("jump")
	Input.action_release("right")
	await ticks(8)
	var landing: Vector2 = room.to_local(room.a.global_position)
	check(room.a.is_on_floor() and landing.x > 480 and landing.x < 608, "A lands on the second bridge at %s" % landing)
	await walk_to(room.a, offset + 598)
	Input.action_press("right")
	Input.action_press("jump")
	await ticks(19)
	await tap("dash")
	await ticks(40)
	Input.action_release("jump")
	Input.action_release("right")
	await ticks(12)
	check(room.a.is_on_floor() and room.to_local(room.a.global_position).x >= 768, "A reaches the far bank")
