extends SceneTree

const FLOORS := [
	"res://floors/01_living/Living.tscn",
	"res://floors/02_lab/Lab.tscn",
	"res://floors/03_storage/Storage.tscn",
	"res://floors/04_lab_return/LabReturn.tscn",
]
const DOOR = preload("res://scenes/devices/FloorDoor.tscn")
const ROOM = preload("res://tests/fixtures/FlatRoom.tscn")
const LEVEL = preload("res://scripts/rooms/level_start.gd")
var errors := 0

func _initialize() -> void:
	run.call_deferred()

func ticks(count: int) -> void:
	for i in count:
		await physics_frame

func check(ok: bool, label: String) -> void:
	if not ok:
		errors += 1
		push_error(label)
	else:
		print("PASS ", label)

func move_for(action: String, frames: int) -> void:
	Input.action_press(action)
	await ticks(frames)
	Input.action_release(action)
	await ticks(4)

func run() -> void:
	check(ProjectSettings.get_setting("application/run/main_scene") == "res://floors/story/CutscenePreview.tscn", "F5 opens the transition preview")
	for i in FLOORS.size():
		# Only the real map configuration and arrival scene are under test.
		# The author can redraw terrain and move the spawns without breaking this route.
		var level = LEVEL.new()
		level.name = FLOORS[i].get_file().get_basename()
		level.map = load(FLOORS[i].get_basename() + ".tres").duplicate()
		level.map.first_room = ROOM.resource_path
		level.room_pause_seconds = 0.24
		var start = ROOM.instantiate()
		level.add_child(start)
		var door_room = start
		var neighbor
		if i == 0:
			neighbor = ROOM.instantiate()
			neighbor.scene_file_path = ""
			neighbor.name = "Practice"
			neighbor.position.x = start.bounds.size.x
			level.add_child(neighbor)
			door_room = neighbor
		var door = DOOR.instantiate()
		door.position = Vector2(240, 288)
		door_room.get_node("Surface").add_child(door)
		if i == 0:
			var unlock = preload("res://scenes/devices/Token.tscn").instantiate()
			unlock.flag = level.map.unlock_flag
			unlock.level_wide = true
			unlock.position = Vector2(185, 268)
			start.get_node("Surface").add_child(unlock)
		root.add_child(level)
		current_scene = level
		await ticks(10)
		check(level.active == start and level.a.is_on_floor() and level.b.is_on_floor(), "both actors land in " + str(level.name))
		if i == 0:
			check(start.status.text.is_empty(), "unobstructed gameplay has no persistent room or control text")
			await move_for("inspect_state", 2)
			check(start.status.text.contains(start.title), "inspect reveals the room status")
			await move_for("inspect_state", 2)
			check(start.status.text.is_empty(), "closing inspect clears the status")
		await move_for("turn", 2)
		check(level.side == (1 if i == 0 else 2), "initial control policy in " + str(level.name))
		if i == 0:
			await move_for("right", 18)
			await move_for("interact", 2)
			await move_for("turn", 2)
			check(level.side == 2, "an author-placed observation token unlocks the other side")
		if level.side == 2:
			await move_for("right", 32)
			check(current_scene == level, "inner actor passes the surface door")
			await move_for("turn", 2)
		if i == 0:
			var body = level.a
			var other_position: Vector2 = level.b.global_position
			var to_neighbor := ceili((start.bounds.end.x - body.position.x) / body.run_speed * Engine.physics_ticks_per_second)
			await move_for("right", to_neighbor + 25)
			check(level.active == neighbor and level.a == body, "walk through a shared edge")
			await move_for("left", 45)
			check(level.active == start and level.b.global_position == other_position, "walk back with the same two actors")
		var expected := str(FLOORS[i + 1]) if i + 1 < FLOORS.size() else ""
		check(level.map.next_floor == expected, "configured destination in " + str(level.name))
		Input.action_press("right")
		for frame in 180:
			await ticks(1)
			if current_scene != level or level.active.notice.contains("Next Floor"):
				break
		Input.action_release("right")
		await ticks(8)
		if expected:
			check(current_scene != null and current_scene.scene_file_path == expected, "walking through the door loads " + expected)
		else:
			check(current_scene == level and level.active.notice.contains("Next Floor"), "an unassigned final door stays in the epilogue")
		if current_scene:
			unload_current_scene()
			await ticks(2)
	quit(1 if errors else 0)
