extends "res://tests/mirror_gallery.gd"
## Walk the redesigned obstacles with normal movement, handoff and interaction inputs.

func enter(path: String) -> void:
	if has_meta("turn_run"):
		remove_meta("turn_run")
	change_scene_to_file(path)
	await scene_changed
	room = current_scene
	await wait_frames(12)

func waypoints(points: Array) -> bool:
	for point in points:
		if not await move_to(point[0], point[1], point[2]):
			for i in room.player.get_slide_collision_count():
				print("Contact: ", room.player.get_slide_collision(i).get_collider().get_path(), " ", room.player.get_slide_collision(i).get_position())
			return false
	return true

func switch_pocket() -> void:
	await enter("res://floors/01_living/Living14.tscn")
	if not await waypoints([[334,448,0],[372,384,1],[435,320,1],[567,320,0]]):
		return
	await wait_frames(45)
	if room.a.position.y < 450:
		push_error("A must fall into the pocket when the brittle roof breaks")
		failures += 1
		return
	await tap("interact")
	await wait_frames(32)
	await tap("turn")
	if not await waypoints([[185,448,0],[229,384,1],[337,320,1],[396,320,1],[467,256,1]]):
		return
	await wait_frames(12)
	if not room.flag_on("release"):
		push_error("Pocket switch and B's high detector must release the door")
		failures += 1
		return
	await tap("turn")
	await waypoints([[645,480,0],[649,416,1],[719,384,1],[809,448,0],[860,448,0]])

func four_landings() -> void:
	await enter("res://floors/04_lab_return/LabReturnAnnex08.tscn")
	# Inner pillar heights give the order 2, 4, 1, 3.
	if not await move_to(272,448):
		return
	await tap("interact")
	await wait_frames(70)
	if not room.flag_on("order_trip") or room.a.position.y < 480:
		push_error("Wrong first input must open the trap under A")
		failures += 1
		return
	# Climb the outer lip of the recovery step, then retrace the marked order.
	if not await waypoints([[304,448,1],[343,384,1],[403,320,1]]):
		return
	await tap("interact")
	await wait_frames(32)
	if room.flag_on("order_trip"):
		push_error("Taking the recovery route and entering the correct first input must restore the floor")
		failures += 1
		return
	await tap("turn")
	if not await waypoints([[182,384,1],[185,320,1],[241,256,1],[365,224,2],[461,192,1],[581,160,2],[657,224,0],[729,256,0],[785,320,0],[752,320,0]]):
		return
	await tap("interact")
	await wait_frames(32)
	await tap("turn")
	if not await waypoints([[335,384,0],[272,448,0]]):
		return
	await tap("interact")
	await wait_frames(32)
	await tap("turn")
	if not await waypoints([[730,256,1],[660,224,1],[597,160,1]]):
		return
	await tap("interact")
	await wait_frames(32)
	if not room.flag_on("labreturnannex08_ordered"):
		push_error("Visit all four buttons from their actual landings")
		failures += 1
	await tap("turn")
	await waypoints([[343,384,1],[403,320,1]])

func exposure_sprint() -> void:
	# Stage the operators at the two controls, then run the entire timed leg.
	await enter("res://floors/02_lab/Lab16.tscn")
	room.a.position = Vector2(304,364)
	await wait_frames(8)
	room.set_side(2)
	room.b.position = Vector2(432,428)
	await wait_frames(8)
	await tap("interact")
	await wait_frames(35)
	room.set_side(1)
	room.a.position = Vector2(528,236)
	room.a.reset_motion()
	await wait_frames(8)
	await tap("interact")
	await wait_frames(32)
	await tap("turn")
	if not room.flag_on("relay"):
		push_error("A must start the exposure while B is still on the grille")
		failures += 1
		return
	if not await waypoints([[616,448,0],[744,448,2],[744,384,1],[744,320,1],[744,256,1],[744,224,1]]):
		return
	if not room.flag_on("release") or room.get_node("Surface/ExposureTimer").remaining <= 0:
		push_error("B must reach the upper observation window during the exposure")
		failures += 1

func run() -> void:
	await switch_pocket()
	await four_landings()
	await exposure_sprint()
	unload_current_scene()
	await wait_frames(12)
	print("Pocket, four landings and exposure sprint: ",failures," failures")
	quit(int(failures > 0))
