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

func cross(level, lower, upper) -> void:
	var actor = level.a
	var floor_y: float = upper.position.y + 448
	var open_cols: Array[int] = []
	for x in range(int(lower.bounds.size.x / 32)):
		if lower.get_node("Surface/Terrain").get_cell_source_id(Vector2i(x,0)) == -1 and upper.get_node("Surface/Terrain").get_cell_source_id(Vector2i(x,17)) == -1:
			open_cols.append(x)
	if open_cols.size() != 3:
		check(false, lower.name + " has no three-cell landing")
		return
	var center: float = (open_cols[1] + 0.5) * 32
	var inward := 1 if center < lower.bounds.size.x/2 else -1
	var shaft_x: float = lower.position.x + center
	var fixture = null
	for node in lower.get_node("Surface").get_children():
		if node.get("lift_speed") != null and absf(node.position.x-center) < 2:
			fixture = node
	var stair := fixture == null
	var ladder: bool = not stair and fixture.style == 1
	release_controls()
	level.end_room_pause()
	level.place_at_entry(level.b,lower,lower.get_node("Entries/Start"))
	level.place_at_entry(actor,lower,lower.get_node("Entries/Start"))
	level.select_side(1)
	actor.global_position = Vector2(shaft_x - (16 * inward if stair else 0),lower.position.y+426)
	level.previous_positions[actor] = actor.global_position
	await ticks(6)
	var action := "right" if inward > 0 else "left"
	var descending := "left" if inward > 0 else "right"
	var at_lip := false
	for frame in 410:
		if stair:
			if actor.is_on_floor() and actor.global_position.y+20 <= floor_y+1:
				at_lip = true
			if actor.is_on_floor() and not Input.is_action_pressed("jump"):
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
	for frame in 90:
		if (actor.global_position.x-shaft_x)*inward <= 30:
			break
		await ticks(1)
	release_controls()
	await ticks(105)
	check(level.residents[actor] == lower and actor.is_on_floor() and absf(actor.global_position.y+20-lower.position.y-448)<4, "%s descent from %s ended at %s" % [lower.name,upper.name,lower.to_local(actor.global_position)])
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
			var timed := device.is_in_group("hazards")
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
