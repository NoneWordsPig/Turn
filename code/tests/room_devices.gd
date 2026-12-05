extends SceneTree

const RECIPE = preload("res://scripts/rooms/recipe.gd")
var errors := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	if ok:
		print("PASS ", label)
	else:
		errors += 1
		push_error(label)

func wait_ticks(n: int) -> void:
	for i in n:
		await physics_frame

func add_device(room, side: String, kind: String, id: String, pos: Vector2):
	var obj = load("res://scenes/devices/%s.tscn" % kind).instantiate()
	obj.name = id
	obj.position = pos
	room.get_node(side).add_child(obj)
	return obj

func run() -> void:
	var room = load("res://tests/fixtures/FlatRoom.tscn").instantiate()
	room.preview_map = room.preview_map.duplicate(true)
	var recipe = RECIPE.new()
	recipe.mode = 2
	recipe.items = PackedStringArray(["alpha","beta"])
	recipe.output = &"ordered"
	recipe.wrong_order = 1
	room.preview_map.recipes.append(recipe)
	var mirror = add_device(room,"Surface","Optic","Mirror",Vector2(200,80))
	mirror.kind = 1
	mirror.slash = false
	add_device(room,"Surface","Optic","Lamp",Vector2(100,80))
	var sensor = add_device(room,"Surface","Optic","Sensor",Vector2(200,140))
	sensor.kind = 3
	sensor.flag = &"water"
	var spikes = add_device(room,"Inner","Spikes","Fire",Vector2(200,260))
	spikes.disabled_by = &"water"
	var crate = add_device(room,"Inner","Crate","SharedBox",Vector2(420,270))
	var rules = load("res://scenes/devices/Rules.tscn").instantiate()
	rules.solid_in = 3
	rules.usable_in = 2
	rules.visible_in = 3
	crate.add_child(rules)
	var lift = add_device(room,"Inner","Lift","Spring",Vector2(650,277))
	var logic = add_device(room,"Surface","Logic","Lock",Vector2.ZERO)
	logic.inputs = PackedStringArray(["water","ordered"])
	logic.output = &"open"
	var gate = preload("res://components/Door.tscn").instantiate()
	gate.corner_origin = true
	gate.size_in_tiles = Vector2(2, 3)
	gate.channel = &"brush_test"
	gate.position = Vector2(768, 160)
	room.get_node("Surface").add_child(gate)
	var paired_bridge = preload("res://components/Bridge.tscn").instantiate()
	paired_bridge.channel = gate.channel
	paired_bridge.position = Vector2(800, 80)
	room.get_node("Inner").add_child(paired_bridge)
	var original_gate = preload("res://components/Door.tscn").instantiate()
	original_gate.position = Vector2(880, 160)
	room.get_node("Surface").add_child(original_gate)
	root.add_child(room)
	current_scene = room
	await wait_ticks(8)
	var gate_shape: CollisionShape2D = gate.get_node("CollisionShape2D")
	check(gate_shape.shape.size == Vector2(64, 96) and gate_shape.position == Vector2(32, 48)
		and gate.get_node("Plate").polygon[2] == Vector2(64, 96), "painted gate covers its rectangle in artwork and collision")
	gate.size_in_tiles = Vector2(1, 2)
	check(gate_shape.shape.size == Vector2(32, 64) and gate_shape.position == Vector2(16, 32)
		and original_gate.get_node("CollisionShape2D").shape.size == Vector2(32, 128), "resizing keeps the corner fixed and other instances independent")
	check(paired_bridge.get_node("CollisionShape2D").disabled, "unpowered paired bridge starts open")
	room.write_flag(&"brush_test", true, false)
	await wait_ticks(2)
	check(gate.skin.animation == &"opening" and gate.skin.voice.stream != null, "gate opening drives matching animated frames and sound")
	check(gate_shape.disabled and not paired_bridge.get_node("CollisionShape2D").disabled, "one channel opens painted door and extends opposite-world bridge")
	check(room.solo_view.zoom == Vector2.ONE and room.solo_view.get_viewport_rect().size == room.bounds.size
		and room.solo_view.get_screen_center_position().is_equal_approx(room.bounds.get_center()), "standard room fits the full camera at fixed scale")
	check(room.flag_on(&"water") and spikes.get_node("Teeth").modulate.a < 0.2, "mirror lights sensor and disables opposite hazard")
	mirror.use(room)
	await wait_ticks(2)
	check(not room.flag_on(&"water"), "turning mirror breaks beam")
	mirror.kind = 2
	mirror.use(room)
	await wait_ticks(2)
	check(room.get_node("Surface/Lamp").lines.size() >= 6, "prism branches into two rays")
	room.write_flag(&"beta",true,true)
	check(not room.flag_on(&"beta"), "sequence rejects wrong first item")
	room.write_flag(&"alpha",true,true)
	room.write_flag(&"beta",true,true)
	await wait_ticks(2)
	check(room.flag_on(&"open"), "ordered level flags and room AND output")
	recipe.mode = 1
	recipe.needed = 1
	room.flags.erase(&"alpha")
	await wait_ticks(2)
	check(room.flag_on(&"ordered"), "count accepts one unique item")
	recipe.mode = 0
	await wait_ticks(2)
	check(not room.flag_on(&"ordered"), "unordered set needs all items")
	room.a.position = crate.position - Vector2(0,36)
	room.b.position = crate.position - Vector2(36,0)
	check(crate.skin.sprite_frames.resource_path.ends_with("crate_lab.tres") and crate.modulate.a == 1, "shared sled shows its physical surface casing")
	room.set_side(2)
	check(crate.skin.sprite_frames.resource_path.ends_with("crate_inner.tres"), "inner view uses the paired inner casing")
	await wait_ticks(6)
	var start_x: float = room.a.position.x
	Input.action_press("right")
	await wait_ticks(24)
	Input.action_release("right")
	check(room.a.is_on_floor() and room.a.position.x > start_x + 20, "B pushes shared crate with A riding")
	room.b.position = lift.position - Vector2(0,26)
	room.b.reset_motion()
	await wait_ticks(7)
	check(room.b.velocity.y < -200, "spring lifts actor")
	room.respawn(room.b)
	await wait_ticks(62)
	check(crate.position == crate.origin and not room.flag_on(&"beta") and not room.flag_on(&"alpha"), "death restores crate and rolls back the room's recipe inputs")
	var validator = load("res://tests/validate_level.gd").new()
	var broken = room.preview_map.duplicate(true)
	broken.first_room = "res://scenes/rooms/RoomTemplate.tscn"
	validator.validate(broken)
	check(str(validator.problems).contains("首房未拼入布局"), "validator rejects unplaced first room")
	validator.free()
	for side in [1, 2]:
		room.set_side(side)
		var actor: CharacterBody2D = room.player
		var start_x_at_edge: float = 30.0 if side == 1 else room.bounds.end.x - 30.0
		var half_width: float = actor.get_node("CollisionShape2D").shape.size.x * 0.5
		var edge_x: float = half_width if side == 1 else room.bounds.end.x - half_width
		var direction := "left" if side == 1 else "right"
		actor.position = Vector2(start_x_at_edge, 270)
		actor.reset_motion()
		Input.action_press(direction)
		await wait_ticks(22)
		var stopped_at: Vector2 = actor.position
		var stable := true
		for frame in 12:
			await wait_ticks(1)
			stable = stable and actor.position.is_equal_approx(stopped_at) and actor.is_on_wall()
		Input.action_release(direction)
		check(stable and absf(stopped_at.x - edge_x) < 1.0, "standalone wall holds actor %s steadily at the edge" % actor.name)
	quit(1 if errors else 0)
