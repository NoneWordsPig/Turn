extends SceneTree

const FIRST := "res://floors/story/living/Chapter.tscn"
var chapter
var failed := false
var cues := {}

func _initialize() -> void:
	run.call_deferred()

func frames(n: int) -> void:
	for i in n:
		await physics_frame
		if is_instance_valid(chapter) and is_instance_valid(chapter.a):
			for who in [chapter.a,chapter.b]:
				var local_x: float = chapter.active.to_local(who.global_position).x
				if chapter.residents[who] != chapter.active or local_x < chapter.active.bounds.position.x or local_x >= chapter.active.bounds.end.x:
					check(false, "body and spirit must occupy the camera room")
			var voice: AudioStreamPlayer2D = chapter.a.get_node("Sounds")
			if voice.playing and voice.stream:
				cues[voice.stream.resource_path.get_file()] = true

func check(ok: bool, event: String) -> void:
	if ok:
		print("PASS ", event)
	else:
		failed = true
		push_error(event)
		quit(1)

func tap(action: String) -> void:
	Input.action_press(action)
	await frames(2)
	Input.action_release(action)
	await frames(3)

func actor():
	return chapter.a if chapter.side == 1 else chapter.b

func go(x: float) -> void:
	var who = actor()
	var dir := signf(x - who.global_position.x)
	var action := "right" if dir == 1 else "left"
	Input.action_press(action)
	for i in 1400:
		if dir * (x - who.global_position.x) < 2:
			break
		await frames(1)
	Input.action_release(action)
	await frames(5)
	check(absf(who.global_position.x - x) < 10, "walk to %.0f (%.0f, %.0f)" % [x,who.global_position.x,who.global_position.y])

func leap(x: float) -> void:
	Input.action_press("jump")
	await frames(3)
	await go(x)
	Input.action_release("jump")
	await frames(38)

func read_at(x: float, title := "") -> void:
	await go(x)
	await tap("interact")
	check(chapter.active.get_node("HUD/Reader").visible, "read paper at %.0f" % x)
	if not title.is_empty():
		check(chapter.active.get_node("HUD/Reader").content.begins_with(title + "\n\n"), "read " + title)
	await tap("interact")

func use_at(x: float) -> void:
	await go(x)
	await tap("interact")
	if actor().hand_motion != actor().Motion.IDLE:
		await frames(16)

func turn() -> void:
	await tap("turn")
	check(chapter.b.is_visible_in_tree() == (chapter.side == 2), "spirit visibility follows active world")

func check_doorways() -> void:
	for room in chapter.rooms:
		for door in room.devices:
			if not door.is_in_group("receivers") or door.artwork != 0:
				continue
			var collider: CollisionShape2D = door.get_node("CollisionShape2D")
			var half_height: float = collider.shape.size.y / 2
			for world in ["Surface","Inner"]:
				var mask := 1 if world == "Surface" else 2
				if not (door.collision_layer & mask):
					continue
				var terrain: TileMapLayer = room.get_node(world + "/Terrain")
				for dy: float in [-half_height - 1, half_height + 1]:
					var point := terrain.to_local(collider.global_position + Vector2(0, dy))
					var tile := terrain.get_cell_tile_data(terrain.local_to_map(point))
					check(tile != null and tile.get_collision_polygons_count(0) > 0, "%s/%s %s touches solid terrain at %.0f" % [room.name,door.name,world,point.y])

func leave(x: float, zone: String) -> void:
	await use_at(x)
	check(chapter.scene_index > 0, "chapter closes through its storyboard")
	await tap("skip_cutscene")
	await frames(10)
	chapter = current_scene
	check(chapter.scene_file_path == "res://floors/story/%s/Chapter.tscn" % zone, "arrived in " + zone)
	check_doorways()

func climb(x: float, deck_y: float) -> void:
	await leap(x)
	check(actor().is_on_floor() and absf(actor().global_position.y + 20 - deck_y) < 2, "land on deck %.0f at %.0f" % [deck_y,x])

func run() -> void:
	change_scene_to_file(FIRST)
	await frames(20)
	chapter = current_scene
	check_doorways()
	await turn()
	check(chapter.side == 1, "handoff locked at waking")
	await use_at(272)
	check(not chapter.active.flag_on("report"), "upper archive is out of reach from the floor")
	await go(145)
	await climb(184,384)
	await climb(254,320)
	await read_at(272)
	await go(624)
	await leap(722)
	await go(1024+55)
	await go(968)
	check(chapter.active.name == &"Living_Pod", "westward crossing reunites both in the previous room")
	await go(1024+345)
	await climb(1024+406,384)
	await climb(1024+475,320)
	await read_at(1024+501)
	await go(1024+551)
	await climb(1024+615,256)
	await use_at(1024+615)
	await turn()
	check(chapter.side == 2 and chapter.a.global_position.distance_to(chapter.b.global_position) < 4, "first departure beside the body")
	await go(1024+744)
	await climb(1024+777,384)
	await climb(1024+838,320)
	await use_at(1024+855)
	await go(1024+935)
	Input.action_press("right")
	await frames(45)
	Input.action_release("right")
	check(chapter.active.name == &"Living_Pantry" and actor().position.x < 1024+960, "inner stop prevents skipping the return to the body")
	await turn()
	await go(2048+186)
	await leap(2048+234)
	await climb(2048+330,352)
	await climb(2048+397,288)
	await use_at(2048+430)
	check(chapter.active.flag_on("winch"), "upper winch energizes inner bridge")
	await turn()
	await go(2048+825)
	check(chapter.active.flag_on("balanced"), "ballast holds lift gate")
	await turn()
	await read_at(2048+906)
	check(cues.has("footstep.wav") and cues.has("grip.wav") and cues.has("takeoff.wav") and cues.has("land.wav") and cues.has("to_outer.wav"), "character cues during play")
	await leave(2048+973,"lab")

	await go(300)
	await climb(346,384)
	await climb(419,320)
	await use_at(469)
	await turn()
	await go(320)
	await climb(361,384)
	await climb(432,320)
	await go(490)
	await climb(531,256)
	await climb(625,256)
	await use_at(628)
	await go(1024+59)
	await go(981)
	check(chapter.active.name == &"Lab_Gallery" and chapter.b.visible, "spirit can lead back through a cleared seam")
	await go(1024+190)
	await turn()
	await go(1024+170)
	await leap(1024+264)
	await turn()
	await go(1024+682)
	await turn()
	check(chapter.a.global_position.x > 1024+690, "body rides inner sled across the trench")
	await leap(1024+745)
	await go(1024+777)
	await climb(1024+821,320)
	await use_at(1024+850)
	await turn()
	await climb(1024+751,384)
	await climb(1024+821,320)
	await use_at(1024+874)
	await go(2048+270)
	await climb(2048+322,384)
	await climb(2048+390,320)
	await climb(2048+449,256)
	await go(2048+465)
	await climb(2048+554,256)
	await use_at(2048+554)
	await turn()
	await go(2048+120)
	await climb(2048+171,384)
	await climb(2048+224,320)
	var source = chapter.active.get_node("Surface/GlassSource")
	check(source.lines.size() >= 2 and source.lines[1].x < 100, "physical shield interrupts the optical path")
	await go(2048+351)
	await use_at(2048+338)
	check(chapter.active.flag_on("calibrated"), "both optical paths and permit release freight lock")
	await go(2048+706)
	await leap(2048+746)
	await tap("dash")
	await frames(14)
	await read_at(2048+891)
	await leave(2048+973,"storage")

	await read_at(133, "E-07 配对牌")
	await turn()
	await go(137)
	await climb(173,384)
	await climb(242,320)
	await go(285)
	await climb(350,256)
	await use_at(378)
	await turn()
	await go(701)
	await leap(803)
	await read_at(901, "货轨异常")
	await use_at(1024+92)
	await frames(80)
	await preload("res://tests/warehouse_route.gd").new(self).run()
	await turn()
	await go(1024+204)
	await climb(1024+247,384)
	await use_at(1024+247)
	check(not chapter.active.flag_on("node_three"), "out-of-order relay rejected")
	await go(1024+626)
	await climb(1024+647,384)
	await climb(1024+683,320)
	await climb(1024+747,256)
	await use_at(1024+754)
	await go(1024+542)
	await frames(30)
	await use_at(1024+503)
	await go(1024+398)
	await frames(25)
	await climb(1024+298,384)
	await use_at(1024+247)
	await turn()
	await read_at(1024+905, "全站联调工单")
	await leave(1024+973,"return_lab")

	var resting_soul: Vector2 = chapter.b.global_position
	await go(466)
	var saw_black := false
	var fade = root.get_node("RespawnFade")
	for i in 95:
		await frames(1)
		saw_black = saw_black or (fade.visible and fade.get_node("Black").color.a == 1.0)
	check(saw_black and not fade.visible, "a lethal fall blacks out the screen and reveals the room")
	check(chapter.a.position.distance_to(chapter.active.get_node("Respawn/A").position) < 3 and chapter.b.global_position.distance_to(resting_soul) < 1, "fall returns body to this room while spirit holds position")

	await turn()
	await go(215)
	await climb(269,384)
	await climb(330,320)
	await climb(401,256)
	await use_at(445)
	await turn()
	await go(732)
	await climb(745,384)
	await climb(798,320)
	await read_at(799)
	await go(1024+480)
	await climb(1024+522,384)
	await climb(1024+581,320)
	await go(1024+620)
	await climb(1024+682,256)
	await use_at(1024+718)
	check(not chapter.active.flag_on("calibration_off"), "live branch requires inner alignment")
	await turn()
	await go(1024+181)
	await climb(1024+224,384)
	await climb(1024+295,320)
	await go(1024+626)
	check(chapter.active.flag_on("aligned"), "anchor holds center pad")
	await turn()
	await tap("interact")
	await frames(9)
	check(chapter.active.flag_on("dock_ready"), "upper isolator releases dock")
	await use_at(1024+973)
	check(chapter.scene_index < 0, "dock waits for the other side in the same room")
	await turn()
	await leap(1024+723)
	await go(1024+965)
	await turn()
	await use_at(1024+973)
	check(chapter.scene_index == 4, "both bodies meet and sign at the dock")
	var ending = chapter.get_node("Memory")
	check(ending.film.stream == ending.FOREST_LIGHT, "dock ending starts in the sunlit forest")
	var score: AudioStreamPlayer = ending.ending_music
	check(score.playing and score.stream.resource_path.ends_with("Beneath_the_Wooden_Bough.mp3"),
		"the ending plays its dedicated score while gameplay is paused")
	check(chapter.get_node("Music").stream_paused, "the floor score yields to the ending")
	ending.film.stream_position = 1.0
	await tap("skip_cutscene")
	await frames(65)
	check(ending.film.stream == ending.FOREST_CAT, "skip advances to the forest cat")
	check(score.playing and is_equal_approx(score.volume_db, ending.ENDING_VOLUME_DB),
		"the ending score survives the first clip transition")
	ending.film.stream_position = 1.0
	await tap("skip_cutscene")
	await frames(65)
	check(current_scene.scene_file_path == "res://main_menu/MainMenu.tscn", "ending returns to title")
	check(not is_instance_valid(score), "the score leaves with the ending")
	quit(1 if failed else 0)
