extends SceneTree
## From each F6 spawn, take the new surface route to the outgoing shaft and back.
const DIRECTORY := "res://floors/01_living/"
var actor
var failures := 0
var room_origin_x := 0.0

func _initialize() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for i in n:
		await physics_frame

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error("%s: %s at %s" % [current_scene.name, label, actor.position])

func open_room(room_name: String) -> void:
	change_scene_to_file(DIRECTORY + room_name + ".tscn")
	await scene_changed
	actor = current_scene.a
	await frames(12)

func move_to(x: float, jumping := false, dash_frame := -1, landing_x := NAN) -> void:
	var goal := x + room_origin_x
	var sign_x := signf(goal - actor.global_position.x)
	var direction := "right" if sign_x > 0 else "left"
	Input.action_press(direction)
	if jumping:
		Input.action_press("jump")
	for frame in 250:
		if (actor.global_position.x - goal) * sign_x >= 0:
			break
		if frame == dash_frame:
			Input.action_press("dash")
		if frame == dash_frame + 2:
			Input.action_release("dash")
		await frames(1)
	Input.action_release(direction)
	Input.action_release("dash")
	Input.action_release("jump")
	await frames(45)
	var expected := goal if is_nan(landing_x) else room_origin_x + landing_x
	check(absf(expected-actor.global_position.x) < 22 and actor.is_on_floor(), "land near x=%d" % (expected - room_origin_x))

func cross_ridge() -> void:
	await move_to(204)
	await move_to(259,true)
	await move_to(350,true)
	await move_to(442,true)
	await move_to(484)
	await move_to(698,true,18)
	await move_to(742)
	await move_to(849,true)

func stairs() -> void:
	await open_room("Living05")
	await cross_ridge()
	await move_to(819,true)
	await move_to(742,true)
	await move_to(687)
	await move_to(480,true,17)
	await move_to(433)
	await move_to(354,true)
	await move_to(261,true)
	await move_to(168)

func duck_and_jump() -> void:
	Input.action_press("left")
	await frames(48)
	Input.action_release("left")
	check(actor.global_position.x-room_origin_x > 776, "standing body must meet the lintel")
	Input.action_press("crouch")
	await move_to(627)
	check(actor.crouching, "low passage allows crouched movement")
	Input.action_release("crouch")
	await frames(4)
	await move_to(444,true,16)
	await move_to(433)
	await move_to(354,true)
	await move_to(150)

func duct() -> void:
	await open_room("LivingAnnex01")
	await duck_and_jump()
	await move_to(299)
	await move_to(379,true)
	await move_to(470)
	await move_to(626,true,16)
	Input.action_press("crouch")
	await move_to(801)
	Input.action_release("crouch")
	await move_to(856)

func cross_island() -> void:
	await move_to(195)
	await move_to(465,true,17)
	await move_to(489)
	await move_to(744,true,17)
	await move_to(860)

func dash_island() -> void:
	await open_room("Living06")
	await cross_island()
	await move_to(720)
	await move_to(495,true,17)
	await move_to(455)
	await move_to(209,true,17)
	await move_to(176,true)

func launch_over_wall() -> void:
	await move_to(724)
	await move_to(584,true)
	await move_to(523)
	await climb_shelves(2)
	await rise_then_move(438)
	var room = current_scene.residents[actor] if room_origin_x != 0 else current_scene
	check(room.to_local(actor.global_position).y < 280, "spring clears the retaining wall")
	await move_to(150)

func rise_then_move(x: float) -> void:
	Input.action_press("jump")
	await frames(13)
	await move_to(x)

func climb_shelves(count: int) -> void:
	for step in count:
		Input.action_press("jump")
		await frames(51)
		Input.action_release("jump")
		await frames(8)

func spring_well() -> void:
	await open_room("LivingAnnex02")
	await launch_over_wall()
	await move_to(201)
	await move_to(289,true)
	await move_to(341,true)
	await move_to(421,true)
	await move_to(566)
	await move_to(605)
	await move_to(716,true)
	await move_to(782)
	await move_to(855,true)

func drop_through(level, outgoing_x: int, next_room: String) -> void:
	var direction := "right" if room_origin_x + outgoing_x > actor.global_position.x else "left"
	Input.action_press(direction)
	for i in 90:
		if absf(actor.global_position.x-room_origin_x-outgoing_x) < 3:
			break
		await frames(1)
	Input.action_release(direction)
	for frame in 720:
		await frames(1)
		if level.residents[actor].name == next_room and actor.is_on_floor() and level.residents[actor].to_local(actor.global_position).y > 393:
			break
	check(level.residents[actor].name == next_room, "descend into " + next_room)

func linked_descent() -> void:
	await open_room("Living")
	var level = current_scene
	var first = level.get_node("Living05")
	level.place_at_entry(actor,first,first.get_node("Entries/Start"))
	level.place_at_entry(level.b,first,first.get_node("Entries/Start"))
	level.select_side(1)
	room_origin_x = first.global_position.x
	await frames(16)
	await cross_ridge()
	await drop_through(level,944,"LivingAnnex01")
	await move_to(856)
	await duck_and_jump()
	await drop_through(level,111,"Living06")
	await move_to(56)
	await climb_shelves(2)
	# Release direction over the high bank. The committed dash finishes on its far side.
	await move_to(173,true,13,225)
	await cross_island()
	await drop_through(level,944,"LivingAnnex02")
	await move_to(856)
	await launch_over_wall()
	await drop_through(level,84,"Living07")
	room_origin_x = 0

func run() -> void:
	await stairs()
	await duct()
	await dash_island()
	await spring_well()
	await linked_descent()
	print("Living descent route failures: ", failures)
	unload_current_scene()
	await frames(3)
	quit(int(failures > 0))
