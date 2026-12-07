extends "res://tests/course_rooms.gd"
## 检查正篇用到的火池素材、箱顶承重点，以及移开梯轨后的实际操作距离。

const BASIN = preload("res://scripts/rooms/basin.gd")

func check_fire_rooms() -> void:
	var fire_count := 0
	for path in FLOORS:
		var floor_node = load(path).instantiate()
		for room in floor_node.get_children():
			if not room.has_method("world_of"):
				continue
			for side_name in ["Surface", "Inner"]:
				for device in room.get_node(side_name).get_children():
					if device.get_script() == BASIN:
						check(device.animated_art, "%s/%s uses the basin atlas" % [room.name, device.name])
						fire_count += int(device.fire)
		floor_node.free()
	check(fire_count >= 7, "all seven main-route fire pools are present")

func check_crate_art() -> void:
	var room = await open_scene("res://floors/03_storage/Storage01.tscn")
	var crate = room.get_node("Surface/Crate1")
	var shape: CollisionShape2D = crate.get_node("CollisionShape2D")
	var hull := shape.transform * shape.shape.get_rect()
	for theme in ["lab", "live", "store", "inner"]:
		crate.show_world_skin(theme)
		var skin: AnimatedSprite2D = crate.skin
		for clip in skin.sprite_frames.get_animation_names():
			for i in skin.sprite_frames.get_frame_count(clip):
				var frame := skin.sprite_frames.get_frame_texture(clip, i)
				var ink := Rect2(frame.get_image().get_used_rect())
				ink.position += skin.offset - frame.get_size() * 0.5
				check((skin.transform * ink).is_equal_approx(hull), "%s/%s frame %d fits the crate" % [theme, clip, i])

func check_mirror_ladders() -> void:
	var room = await open_scene("res://floors/02_lab/LabAnnex07.tscn")
	for mirror in room.optics:
		if not mirror.can_use():
			continue
		var ladder
		for fixture in room.get_node("Surface").get_children():
			if fixture.get("ladder_tiles") == null or fixture.style != 1:
				continue
			var dx: float = absf(fixture.position.x - mirror.position.x)
			if is_equal_approx(dx, 32.0) and fixture.position.y - 16 <= mirror.position.y:
				ladder = fixture
				break
		check(ladder != null, "offset access ladder for " + str(mirror.name))
		if ladder == null:
			continue
		room.a.position = Vector2(ladder.position.x, 428)
		room.a.reset_motion()
		await ticks(4)
		Input.action_press("jump")
		for i in 150:
			if room.nearest() == mirror:
				break
			await ticks(1)
		Input.action_release("jump")
		check(room.nearest() == mirror, "can climb within reach of " + str(mirror.name))
		if mirror.required_flag:
			var before: bool = mirror.slash
			await tap("interact")
			check(mirror.slash == before, "upper handle requires inspection")
			room.set_side(2)
			room.b.position = Vector2(688, 140)
			room.b.reset_motion()
			await ticks(4)
			await tap("interact")
			await ticks(30)
			check(room.flag_on("inspected_maze"), "B signs off on the first reflected beam")
			room.set_side(1)
			room.a.position = Vector2(ladder.position.x, mirror.position.y)
			room.a.reset_motion()
		var was_slash: bool = mirror.slash
		await tap("interact")
		check(mirror.slash != was_slash, "can turn " + str(mirror.name) + " from its ladder")

func run() -> void:
	check_fire_rooms()
	await check_crate_art()
	await check_mirror_ladders()
	unload_current_scene()
	await ticks(2)
	print("Course art alignment: ", errors, " failures")
	quit(int(errors > 0))
