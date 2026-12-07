extends SceneTree

var errors := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, message: String) -> void:
	if ok:
		print("PASS ", message)
	else:
		push_error(message)
		errors += 1

func ticks(n: int) -> void:
	for i in n:
		await physics_frame

func place(parent: Node, kind: String, point: Vector2):
	var device = load("res://scenes/devices/%s.tscn" % kind).instantiate()
	device.name = kind
	device.position = point
	parent.add_child(device)
	return device

func run() -> void:
	var room = preload("res://tests/fixtures/FlatRoom.tscn").instantiate()
	var world := room.get_node("Surface")
	# Leave clearance around the press in its retracted (post-death) position.
	room.get_node("Respawn/A").position = Vector2(55,268)
	var head = place(world, "Piston", Vector2(96,256))
	head.channel = &"feed"
	head.travel_tiles = 3
	var crate = place(world, "Crate", Vector2(151,270))
	var spikes = place(world, "Spikes", Vector2(110,247))
	spikes.direction = 1
	spikes.mount_path = spikes.get_path_to(head)
	spikes.disabled_by = &"safe"
	var deck = place(world, "Elevator", Vector2(480,256))
	deck.channel = &"!feed"
	deck.travel_tiles = 2
	var detector = place(world, "Detector", Vector2(320,224))
	detector.size_in_tiles = Vector2i(2,2)
	detector.flag = &"seen"
	detector.required_flag = &"permit"
	var plate = place(world, "Plate", Vector2(350,282))
	plate.required_flag = &"seen"
	plate.flag = &"occupied"
	root.add_child(room)
	current_scene = room
	room.write_flag(&"safe",true,false)
	room.write_flag(&"feed",true,false)
	room.a.position = Vector2(181,268)
	await ticks(100)
	check(head.position.is_equal_approx(head.home + Vector2(96,0)), "piston completes three grid cells")
	check(crate.position.x > 236 and room.a.position.x > 264, "piston pushes a crate and the player ahead of it")
	check(spikes.position.is_equal_approx(spikes.origin + Vector2(96,0)), "attached spikes track extended head")
	room.a.position = Vector2(510,236)
	room.write_flag(&"feed",false,false)
	await ticks(100)
	check(head.position.is_equal_approx(head.home) and spikes.position.is_equal_approx(spikes.origin), "head and spikes return together")
	check(deck.position.is_equal_approx(deck.home + Vector2(0,-64)) and absf(room.a.position.y-172)<2, "inverted elevator rises with rider")
	room.a.position = Vector2(354,268)
	await ticks(6)
	check(not room.flag_on("seen"), "detector waits for prerequisite")
	room.write_flag(&"permit",true,false)
	await ticks(6)
	check(room.flag_on("seen") and room.flag_on("occupied"), "detector enables a separate trigger")
	room.a.position.x = 410
	crate.position = Vector2(348,270)
	await ticks(6)
	check(room.flag_on("seen"), "crate triggers enabled detector")
	detector.accept_crates = false
	await ticks(4)
	check(not room.flag_on("seen") and not room.flag_on("occupied"), "crate filter releases both continuous outputs")
	detector.mode = 2
	detector.show_texture = false
	room.a.position.x = 353
	await ticks(4)
	room.a.position.x = 400
	await ticks(4)
	check(room.flag_on("seen"), "invisible latched detector retains flag after exit")
	detector.mode = 1
	await ticks(4)
	room.a.position.x = 343
	var pulses := 0
	for i in 12:
		await ticks(1)
		pulses += int(room.flag_on("seen"))
	check(pulses == 1, "pulse detector emits once on entry")
	room.write_flag(&"feed",true,false)
	await ticks(100)
	room.write_flag(&"safe",false,false)
	room.a.global_position = spikes.global_position + Vector2(5, 0)
	await ticks(10)
	check(paused and root.get_node("RespawnFade").visible, "live spikes hit player at the extended head")
	await ticks(80)
	check(not paused and not root.get_node("RespawnFade").visible, "contact resumes after respawn")
	room.write_flag(&"safe", true, false)
	room.write_flag(&"feed", false, false)
	await ticks(90)
	var stop := preload("res://components/Platform.tscn").instantiate()
	stop.position = Vector2(250,255)
	world.add_child(stop)
	crate.position = Vector2(148,270)
	room.a.position = Vector2(183,268)
	room.write_flag(&"feed", true, false)
	await ticks(90)
	var stalled: float = head.distance
	check(stalled < 32 and room.a.position.x < 202, "piston stalls before pinning player against wall")
	await ticks(10)
	check(is_equal_approx(head.distance, stalled), "blocked head stays still")
	stop.queue_free()
	await ticks(100)
	check(is_equal_approx(head.distance,96), "head completes travel when obstruction clears")
	for direction in 4:
		head.position = Vector2(640,128)
		head.home = head.position
		head.distance = 0
		head.direction = direction
		head.travel_tiles = 1
		await ticks(28)
		check(head.position.is_equal_approx(head.home + head.AXES[direction] * 32), "one exact tile on axis %d" % direction)
	check_spike_directions(world)
	quit(1 if errors else 0)

func check_spike_directions(world: Node) -> void:
	var probe := CharacterBody2D.new()
	probe.collision_layer = 0
	probe.collision_mask = 0
	var collider := CollisionShape2D.new()
	collider.name = "CollisionShape2D"
	var box := RectangleShape2D.new()
	box.size = Vector2.ONE
	collider.shape = box
	probe.add_child(collider)
	root.add_child(probe)
	var presets := ["Spikes", "SpikesRight", "SpikesDown", "SpikesLeft"]
	var axes := [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]
	for direction in presets.size():
		var spike = place(world, presets[direction], Vector2(700, 100))
		var axis: Vector2 = axes[direction]
		probe.global_position = spike.global_position + axis * 6
		var hits_tip: bool = spike.touches_actor(probe)
		probe.global_position = spike.global_position - axis * 5
		var clears_base: bool = not spike.touches_actor(probe)
		probe.global_position = spike.global_position + axis * 4 + axis.orthogonal() * 20
		var clears_edge: bool = not spike.touches_actor(probe)
		check(hits_tip and clears_base and clears_edge, "%s only hits at the reduced tip area" % presets[direction])
		check(spike.brush_offset() == -9 * axis and (-spike.skin.transform.y).normalized().is_equal_approx(axis),
			"%s aligns brush placement and art with its tip" % presets[direction])
		spike.free()
	probe.free()
