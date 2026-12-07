extends SceneTree
## 全程使用玩家输入解开 Lab21 双侧联锁。
var room
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func wait_frames(n: int) -> void:
	for i in n:
		await physics_frame

func tap(action: String) -> void:
	Input.action_press(action)
	await wait_frames(2)
	Input.action_release(action)
	await wait_frames(2)

func move_to(x: float, footing: float, jump := 0) -> bool:
	var actor = room.player
	if jump:
		Input.action_press("jump")
	for i in 150:
		if jump == 2 and i == 5:
			Input.action_press("dash")
		elif i == 8:
			Input.action_release("dash")
		var dx: float = x-actor.position.x
		for side in ["left","right"]:
			if (side == "left" and dx < -3) or (side == "right" and dx > 3):
				Input.action_press(side)
			else:
				Input.action_release(side)
		if i > 4 and absf(dx)<6 and absf(footing-actor.position.y-20)<4 and actor.is_on_floor():
			break
		await physics_frame
	for action in ["left","right","jump","dash"]:
		Input.action_release(action)
	await wait_frames(4)
	if absf(x-actor.position.x)>14 or absf(footing-actor.position.y-20)>5:
		push_error("Gallery waypoint %s from %s" % [Vector2(x,footing), actor.position])
		failures += 1
		return false
	return true

func run() -> void:
	change_scene_to_file("res://floors/02_lab/Lab21.tscn")
	await scene_changed
	room = current_scene
	await wait_frames(6)
	# Walk the lower trench, then climb the open end of each consecutive deck.
	var route := [
		[320,448,0,1],[362,448,0,0],[403,416,1,0],[530,448,2,0],
		[774,448,0,0],[774,384,1,0],[764,320,1,0],[744,320,0,0],
		[678,320,1,0],[628,320,0,0],[585,288,1,0],[547,320,0,0],[258,320,0,0],
		[224,288,1,0],[228,224,1,0],[248,224,0,0],[314,224,2,0],[397,224,0,0],
		[433,192,1,0],[520,224,0,0],[778,224,0,0],[776,192,1,0],[770,128,1,0],
		[680,128,1,0],[620,128,0,1]]
	for waypoint in route:
		if not await move_to(waypoint[0],waypoint[1],waypoint[2]):
			break
		if waypoint[3]:
			await tap("interact")
		if waypoint == route[0]:
			await wait_frames(4)
			if not room.flag_on("serpent") or room.flag_on("release"):
				push_error("The lower mirror must feed the upper gallery before release")
				failures += 1
			await tap("turn")
			await move_to(336,448)
			await tap("interact")
			await wait_frames(4)
			if not room.flag_on("paired") or room.flag_on("release"):
				push_error("The projection should enable only the top contact")
				failures += 1
			await tap("turn")
	await wait_frames(32)
	if not room.flag_on("release"):
		push_error("A must climb to the upper contact after B tunes the prism")
		failures += 1
	print("Mirror gallery input route: ",failures," failures")
	unload_current_scene()
	await wait_frames(4)
	quit(int(failures>0))
