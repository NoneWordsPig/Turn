extends SceneTree

const LAB := preload("res://tests/audio-binging/AudioLab.tscn")
const TRANSITION_CLIPS := {
	"lever": {"switch_on": "switch_on", "switch_off": "switch_off"},
	"button": {"press": "press", "release": "release"},
	"pressure_plate": {"press": "press", "release": "release"},
	"sliding_door": {"opening": "opening", "closing": "closing"},
	"bridge": {"deploy": "deploy", "retract": "retract"},
	"door_lock": {"unlock": "unlock", "relock": "relock"},
	"record": {"open": "open", "close": "open"},
	"key": {"collect": "collect"},
	"optic_mirror": {"rotate": "rotate_a_to_b"},
	"optic_prism": {"rotate": "rotate_a_to_b"},
	"optic_receiver": {"light_up": "light_up", "dim": "dim"},
	"spikes": {"arm": "arm", "disarm": "disarm"},
	"breakable_wall": {"break": "breaking"},
	"fragile_floor": {"collapse": "collapse", "warning": "warning"},
	"timed_switch": {"trigger": "trigger"},
	"tuning_dial": {"step": "step"},
	"coupled_anchor": {"engage": "engage", "settle": "settle"},
	"spring": {"launch": "release"},
}

var level
var bank
var seen := {}
var previewed := {}
var errors := PackedStringArray()

func _initialize() -> void:
	run.call_deferred()

func verify(value: bool, message: String) -> void:
	if not value:
		errors.append(message)
		push_error(message)

func frames(count: int) -> void:
	for index in count:
		await physics_frame

func tap(action: StringName, held := 1) -> void:
	Input.action_press(action)
	await frames(held)
	Input.action_release(action)
	await frames(2)

func tap_pad(button: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.device = 1
	event.button_index = button
	event.pressed = true
	Input.parse_input_event(event)
	await frames(1)
	var release := event.duplicate() as InputEventJoypadButton
	release.pressed = false
	Input.parse_input_event(release)
	await frames(2)

func walk(target: float, limit := 260, jump := false) -> bool:
	var actor: Node2D = level.active.player
	var right := actor.global_position.x < target
	var action := &"right" if right else &"left"
	Input.action_press(action)
	if jump:
		Input.action_press(&"jump")
	var success := false
	for index in limit:
		await physics_frame
		var distance := target - actor.global_position.x
		if (right and distance < 4.0) or (not right and distance > -4.0):
			success = true
			break
	Input.action_release(action)
	if jump:
		Input.action_release(&"jump")
	await frames(4)
	return success

func go(x: float, jump := false) -> void:
	var room_position: float = level.active.global_position.x
	var target := room_position + x
	verify(await walk(target, 240, jump), "%s 无法从 X %d 到达 X %d" % [
		level.active.name, int(level.active.player.global_position.x - room_position), int(x),
	])

func room_is(expected: String) -> void:
	verify(level.active.name == expected, "预期进入 %s，实际为 %s" % [expected, level.active.name])

func mark(event_id: String, variant: int, previewing: bool) -> void:
	if previewing:
		previewed[event_id] = variant
	else:
		seen[event_id] = variant

func select_variant(event_id: String, number: int) -> void:
	var parts := event_id.rsplit("/", true, 1)
	var group_index: int = bank.groups.find(parts[0])
	bank.group_picker.select(group_index)
	bank.group_picker.item_selected.emit(group_index)
	for index in bank.event_picker.item_count:
		if bank.event_picker.get_item_text(index) == parts[1]:
			bank.event_picker.select(index)
			bank.event_picker.item_selected.emit(index)
			break
	bank.variant_picker.select(number - 1)
	bank.variant_picker.item_selected.emit(number - 1)

func run() -> void:
	level = LAB.instantiate()
	root.add_child(level)
	current_scene = level
	bank = level.get_node("Audio")
	bank.clip_played.connect(mark)
	await frames(8)
	check_bank()
	check_art()
	check_transition_lengths()
	await verify_locked_seam()
	await motion()
	await switches()
	await cargo()
	await access()
	await optics()
	await power()
	await structures()
	await resonance()
	await check_resets()
	var unplayed := PackedStringArray()
	for event_id in bank.catalog:
		if not seen.has(event_id):
			unplayed.append(event_id)
	unplayed.sort()
	print("Audio Lab · %d rooms · %d/%d live events · %d failures" % [
		level.rooms.size(), seen.size(), bank.catalog.size(), errors.size(),
	])
	if not unplayed.is_empty():
		print("Events still to exercise: ", unplayed)
	verify(unplayed.is_empty(), "所有音效事件都应在实机路线触发")
	bank.stop_all()
	current_scene = null
	level.queue_free()
	for index in 15:
		# Allow the audio mixer to retire voices before a fixed-FPS headless run exits.
		OS.delay_msec(5)
		await process_frame
	quit(0 if errors.is_empty() else 1)

func check_bank() -> void:
	verify(bank.catalog.size() == 71, "目录应收录 71 个有音效的事件")
	verify(not bank.catalog.has("character/turning/pivot") and not bank.groups.has("character/turning"), "面板应跳过空的转身目录")
	verify(not bank.catalog.has("character/running/stop"), "跑步停止时应保持安静")
	var files := 0
	for event_id: String in bank.catalog:
		for number in range(1, bank.catalog[event_id].size() + 1):
			var stream: AudioStream = bank.stream_for(event_id, number)
			verify(stream is AudioStreamWAV and stream.get_length() > 0.0, "无法加载 %s · %d" % [event_id, number])
			if stream:
				verify(stream.get_length() <= 0.4, "音效超过 400 毫秒 " + event_id)
			if stream is AudioStreamWAV and bank.is_loop(event_id):
				verify(stream.loop_mode == AudioStreamWAV.LOOP_FORWARD and stream.loop_end > 0, "循环端点无效 " + event_id)
			files += 1
	verify(files == 126, "应导入 126 条音效")
	var takeoff: Array = bank.catalog["character/jumping/takeoff"]
	verify(takeoff == ["takeoff.wav"], "起跳应使用独立的轻气流音")
	const STEP := "character/running/footstep"
	bank.toggle_panel()
	verify(bank.panel.visible, "试听面板应当展开")
	select_variant(STEP, 3)
	bank.preview()
	verify(previewed.get(STEP) == 3, "试听应选择备选 3")
	bank.toggle_panel()
	verify(not bank.preview_player.playing, "隐藏面板应停止试听")

func check_art() -> void:
	for actor in [level.a, level.b]:
		var art := actor.get_node("Art") as AnimatedSprite2D
		verify(art.sprite_frames.get_frame_count(&"idle") > 0 and not actor.get_node("Body").visible, "两侧角色应使用美术帧")
		verify(art.sprite_frames.get_frame_count(&"squat_hold") == 4 and art.sprite_frames.get_frame_count(&"squat_walk") == 6, "两侧角色应载入现成的蹲姿和蹲走帧")
		verify(art.sprite_frames.get_frame_count(&"press_tap") == 5, "两侧应载入按键帧")
		for action in ["push", "pull"]:
			verify(art.sprite_frames.get_frame_count(StringName(action + "_once")) == 6
				and art.sprite_frames.get_frame_count(StringName(action + "_loop")) == 6, "两侧应载入单次及持续推拉帧")
	for room in level.rooms:
		for world in ["Surface", "Inner"]:
			var terrain = room.get_node(world + "/TerrainArt")
			verify(terrain.tile_sources["center_00"] != null, "%s/%s 应使用 art 地块" % [room.name, world])
		var has_art: bool = not room.room_art.bindings.is_empty() or not room.get_node("Surface").find_children("*", "Sprite2D", true, false).is_empty()
		verify(has_art, "%s 应装配机关贴图" % room.name)
		for visual in room.room_art.bindings:
			verify(visual.sprite_frames.get_animation_names().size() > 0, "%s 缺少 %s 贴图" % [room.name, visual.part])

func check_transition_lengths() -> void:
	var checked := {}
	for room in level.rooms:
		for visual in room.room_art.bindings:
			var part: String = "spring" if visual.get_parent().has_signal("launched") else visual.part
			for event: String in TRANSITION_CLIPS.get(part, {}):
				var key := "mechanisms/%s/%s" % [part, event]
				if checked.has(key):
					continue
				var clip: StringName = TRANSITION_CLIPS[part][event]
				var sprite_frames: SpriteFrames = visual.sprite_frames
				var duration := 0.0
				for index in sprite_frames.get_frame_count(clip):
					duration += sprite_frames.get_frame_duration(clip, index)
				duration /= sprite_frames.get_animation_speed(clip)
				for variant in range(1, bank.catalog[key].size() + 1):
					var stream: AudioStream = bank.stream_for(key, variant)
					verify(absf(stream.get_length() - duration) <= 1.0 / 60.0, "音效长度与动画相差超过一帧 " + key)
				checked[key] = true
	var expected := 0
	for part in TRANSITION_CLIPS.values():
		expected += part.size()
	verify(checked.size() == expected, "所有机关动画都应参与时长核对")

func verify_locked_seam() -> void:
	await tap_pad(JOY_BUTTON_LEFT_SHOULDER)
	verify(level.side == 2, "LB 应切到里侧")
	verify(is_equal_approx(level.b.modulate.a, 1.0), "里侧角色应在当前世界完整显示")
	await frames(10)
	Input.action_press(&"crouch")
	await frames(24)
	var art := level.b.get_node("Art") as AnimatedSprite2D
	verify(level.b.crouched and art.animation == &"squat_hold" and art.scale.is_equal_approx(Vector2.ONE), "蹲姿应使用原画帧")
	Input.action_press(&"right")
	await frames(12)
	verify(art.animation == &"squat_walk", "蹲姿移动应播放蹲走帧")
	Input.action_release(&"right")
	Input.action_release(&"crouch")
	await frames(15)
	await go(132)
	await go(239, true)
	verify(not await walk(810, 200), "灵不能先跨过动作试验场的共边")
	room_is("MotionLab")
	verify(level.a.global_position.x < 768 and level.b.global_position.x < 768, "两侧都应该留在首房")
	await tap(&"turn")

func check_spirit_spawn() -> void:
	var spawn: Vector2 = level.active.get_node("Entries/Start/B").global_position
	verify(level.residents[level.b] == level.active and level.b.global_position == spawn and level.b.awaiting_control,
		"灵应跟到目标房间，并在默认位置等候首次切换")

func motion() -> void:
	room_is("MotionLab")
	await go(126)
	verify(seen.get("character/running/footstep") == 3, "脚步的实机触发应使用同一备选")
	await tap(&"dash")
	await frames(20)
	await tap(&"jump", 16)
	await frames(30)
	await go(111)
	await tap(&"dash")
	await frames(20)
	await tap(&"turn")
	await tap(&"turn")
	await go(132)
	await go(239, true)
	await go(485)
	await tap(&"jump", 20)
	await frames(45)
	await go(613)
	await tap(&"jump", 20)
	await frames(45)
	await go(810)
	room_is("SwitchBay")
	check_spirit_spawn()
	await tap(&"turn")
	room_is("SwitchBay")
	verify(not level.b.awaiting_control, "首次切换应唤醒灵")
	await go(157)
	var position_before: Vector2 = level.b.global_position
	await tap(&"turn")
	await tap(&"turn")
	verify(level.b.global_position.distance_to(position_before) < 1.0, "同房切换应保留灵的位置")
	await tap(&"turn")

func switches() -> void:
	await go(110)
	await tap_pad(JOY_BUTTON_X)
	verify(level.active.get_node("HUD/Reader").visible, "手柄 X 应打开记录")
	await tap_pad(JOY_BUTTON_X)
	verify(not level.active.get_node("HUD/Reader").visible, "手柄 X 应关闭记录")
	await tap(&"turn")
	await go(112)
	await check_button("Inner/SpiritButton")
	await tap(&"turn")
	await go(212)
	await tap(&"interact")
	verify(level.a.art.animation == &"push_once", "从左向右拨拉杆应播放推的单次动作")
	var shutter: Node2D = level.active.get_node("Surface/Shutter")
	var opening_voice = bank.transition_voices.get(shutter)
	verify(is_instance_valid(opening_voice), "开门应启动该门的声音")
	await tap(&"interact")
	verify(level.a.art.animation == &"pull_once", "从右向左拨回拉杆应播放拉的单次动作")
	verify(not is_instance_valid(opening_voice) and bank.transition_voices.has(shutter), "反向关门时应结束旧的开门声")
	await tap(&"interact")
	await go(402)
	await tap(&"interact")
	await tap(&"interact")
	await tap(&"interact")
	await go(620)
	await check_button("Surface/PushButton")
	await check_button("Surface/PushButton")
	await go(810)
	room_is("CargoBay")

func check_button(path: String) -> void:
	var room = level.active
	var button = room.get_node(path)
	var actor = room.player
	var visual: AnimatedSprite2D
	for binding in room.room_art.bindings:
		if binding.get_parent() == button:
			visual = binding
			break
	var was_used: bool = room.flag_on(button.flag)
	await tap(&"interact")
	verify(actor.art.animation == &"press_tap" and button.button_press_revision != room.audio_revision
		and room.flag_on(button.flag) == was_used, "伸手阶段应先播放按压原画")
	await frames(5)
	var voice = bank.transition_voices.get(button)
	verify(visual and visual.animation == &"press" and button.button_press_revision == room.audio_revision and room.flag_on(button.flag)
		and is_instance_valid(voice) and voice.stream == bank.stream_for("mechanisms/button/press"), "接触时应按下按钮并开始播放按压音")
	await frames(11)
	voice = bank.transition_voices.get(button)
	verify(visual and visual.animation == &"release" and button.button_press_revision == -1 and is_instance_valid(voice)
		and voice.stream == bank.stream_for("mechanisms/button/release"), "按钮弹起时应播放释放音")
	await frames(10)

func cargo() -> void:
	check_spirit_spawn()
	await tap(&"turn")
	room_is("CargoBay")
	await go(79)
	await check_crate("Inner/PracticeCrate", &"right", "pull")
	await go(689)
	await tap(&"interact")
	await frames(25)
	room_is("CargoBay")
	verify(level.active.notice == "由肉身通过后，灵会跟进", "灵操作升降通道时应有跟随提示")
	await tap(&"turn")
	await go(180)
	await check_crate("Surface/Ballast", &"right", "push")
	await check_crate("Surface/Ballast", &"left", "pull")
	Input.action_press(&"right")
	await frames(100)
	verify(level.active.flag_on(&"sound_cargo_plate"), "箱子应压住负载板")
	verify(not bank.loops.has(level.active.get_node("Surface/Ballast")), "箱子顶住挡块后应停播摩擦循环")
	verify(level.a.art.animation == &"push_hold" and seen.has("character/pull_push/effort"), "箱子受阻时应进入顶住姿势并发出用力音")
	Input.action_release(&"right")
	await frames(4)
	await go(417, true)
	await go(689)
	await tap(&"interact")
	await frames(25)
	room_is("AccessBay")
	check_spirit_spawn()
	await tap(&"turn")
	room_is("AccessBay")
	await tap(&"turn")

func check_crate(path: String, direction: StringName, action: String) -> void:
	var crate: Node2D = level.active.get_node(path)
	var actor = level.active.player
	var context := "%s %s" % [path, action]
	var start_x := crate.global_position.x
	var separation: float = actor.global_position.x - start_x
	Input.action_press(&"interact")
	Input.action_press(direction)
	await frames(3)
	verify(actor.art.animation == StringName(action + "_start"), "%s 抓握时应播放起手，实际 %s，初始距离 %s" % [context, actor.art.animation, separation])
	await frames(20)
	var dx := crate.global_position.x - start_x
	verify(absf(dx) > 30.0 and signf(dx) == (1.0 if direction == &"right" else -1.0)
		and is_equal_approx(actor.global_position.x - crate.global_position.x, separation), context + " 时角色和箱子应一起移动")
	verify(actor.art.animation == StringName(action + "_loop") and bank.loops.has(crate), context + " 应播放推拉循环和滑动声")
	Input.action_release(direction)
	await frames(4)
	verify(actor.art.animation == StringName(action + "_hold") and not bank.loops.has(crate), context + " 停住后应继续抓握并停播滑动声")
	Input.action_release(&"interact")
	await frames(3)
	verify(actor.art.animation == StringName(action + "_end") and actor.held_crate == null, context + " 松手应播放推拉结束动作")
	await frames(9)

func access() -> void:
	await go(635)
	await tap(&"interact")
	room_is("AccessBay")
	verify(seen.has("mechanisms/portal/blocked"), "上锁通道应播放拒绝音")
	await go(477)
	await tap(&"interact")
	await go(368)
	await tap(&"interact")
	await go(316)
	await tap(&"interact")
	await tap(&"interact")
	await go(477)
	await tap(&"interact")
	await go(635)
	await tap(&"interact")
	await frames(25)
	room_is("OpticsBay")

func optics() -> void:
	await go(463)
	await tap(&"interact")
	verify(level.a.art.animation in [&"push_once", &"pull_once"], "操作反光镜应播放推拉原画")
	await tap(&"interact")
	await tap(&"interact")
	await go(238)
	await tap(&"interact")
	verify(level.a.art.animation in [&"push_once", &"pull_once"], "操作棱镜应播放推拉原画")
	await go(-85)
	room_is("PowerBay")
	for source in bank.loops:
		verify(not source.is_in_group("optics"), "离开光路间应停播两台光源")

func power() -> void:
	await tap(&"left", 34)
	await frames(20)
	verify(seen.has("mechanisms/spikes/hit") and seen.has("character/respawn/return"), "撞针后应有受击和重生音")
	await go(656)
	await tap(&"interact")
	await tap(&"interact")
	await tap(&"interact")
	for x in [504, 384, 260]:
		await go(x)
		await tap(&"interact")
		await frames(10)
		await tap(&"interact")
	await go(74)
	await tap(&"interact")
	await frames(25)
	room_is("StructureBay")

func structures() -> void:
	await go(194)
	await tap(&"interact")
	await frames(95)
	await go(415)
	await frames(90)
	verify(seen.has("mechanisms/fragile_floor/collapse"), "易碎地板踩住后应塌落")
	await go(365)
	await go(482, true)
	await go(533)
	await tap(&"dash")
	await frames(18)
	await tap(&"dash")
	await frames(18)
	await go(830)
	room_is("ResonanceBay")

func resonance() -> void:
	await go(138)
	await tap(&"interact")
	await frames(365)
	await go(330)
	await tap(&"interact")
	await tap(&"interact")
	await go(452)
	await tap(&"interact")
	await frames(115)
	await go(679)
	await tap(&"interact")
	verify(level.completed, "全线应能走到终点")
	verify(bank.loops.is_empty(), "结束时应没有持续音")

func check_resets() -> void:
	await tap(&"reset")
	verify(not level.completed and not level.active.flag_on(&"sound_resonance_dial"), "R 应清除终端房本地状态")
	verify(level.active.flag_on(&"sound_access_clear"), "R 应保留跨房印记")
	verify(bank.variant_number("character/running/footstep") == 3, "R 应保留当前选音")
	await tap(&"reset_level")
	level = current_scene
	bank = level.get_node("Audio")
	room_is("MotionLab")
	verify(not level.active.flag_on(&"sound_access_clear"), "F4 应清除整关印记")
	check_spirit_spawn()
	verify(bank.variant_number("character/running/footstep") == 1, "F4 应恢复默认备选")
