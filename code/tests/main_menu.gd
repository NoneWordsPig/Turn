extends SceneTree

const TITLE := "res://main_menu/MainMenu.tscn"
const OPENING := "res://floors/01_living/Living.tscn"
const LAB := "res://floors/02_lab/Lab.tscn"
const LAB_FIRST := "res://floors/02_lab/Lab01.tscn"
const LAB_CHECKPOINT := "res://floors/02_lab/Lab12.tscn"
const DOOR := preload("res://scenes/devices/FloorDoor.tscn")

var session
var errors := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(result: bool, label: String) -> void:
	if result:
		print("PASS ", label)
	else:
		errors += 1
		push_error(label)

func _frames(count := 3) -> void:
	for i in count:
		await process_frame

func _joy(button: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = true
	Input.parse_input_event(event)
	await _frames(1)
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	await _frames()

func _stick(axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)
	await _frames()
	event = event.duplicate()
	event.axis_value = 0.0
	Input.parse_input_event(event)
	await _frames()

func _key(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = true
	Input.parse_input_event(event)
	await _frames(1)
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	await _frames()

func _click(path: String) -> void:
	var button: Button = current_scene.get_node("Rows/" + path)
	var point := button.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = point
	motion.global_position = point
	root.push_input(motion, true)
	var event := InputEventMouseButton.new()
	event.position = point
	event.global_position = point
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	root.push_input(event, true)
	await _frames(1)
	event = event.duplicate()
	event.pressed = false
	root.push_input(event, true)
	await _frames()

func _focused(name: String) -> bool:
	var control := root.gui_get_focus_owner()
	return control != null and control.name == name

func _skip_film() -> void:
	current_scene.memory.film.stream_position = 1.0
	await _joy(JOY_BUTTON_Y)
	await _frames(65)

func _check_room_selection() -> void:
	await _frames()
	await _click("SelectRoom")
	var floors: OptionButton = current_scene.get_node("Rows/Floor")
	var rooms: OptionButton = current_scene.get_node("Rows/Room")
	_check(floors.item_count == 4, "four selectable floors")
	for index in floors.item_count:
		floors.select(index)
		floors.item_selected.emit(index)
		_check(rooms.item_count == (15 if index == 3 else 20), "all current rooms on floor %d" % (index + 1))
	floors.select(1)
	floors.item_selected.emit(1)
	rooms.select(19)
	rooms.item_selected.emit(19)
	await _click("ChooseSlot")
	await _click("Slot3")
	await _click("Confirm")
	await _frames(10)
	var level = current_scene
	_check(level.scene_file_path == LAB and level.active.name == &"Lab21", "selected room inside the complete lab floor")
	_check(level.residents[level.a] == level.active and level.residents[level.b] == level.active, "both actors start in selected room")
	var saved: Dictionary = session.read_slot(3)
	_check(level.active.flag_on("trunk") and saved.level == LAB and saved.room == level.active.scene_file_path, "earlier optical links supply the final room and the selected room is saved")
	session.return_to_title()
	await scene_changed
	_check(session.launch(3, false) == OK, "the selected-room checkpoint can be read normally")
	await scene_changed
	await _frames(10)
	_check(current_scene.active.name == &"Lab21" and current_scene.active.flag_on("trunk"), "resuming the final room restores the multi-room beam feed")
	session.return_to_title()
	await scene_changed

func _cross_lab_seam(level) -> void:
	var source = level.get_node("Lab11")
	var target = level.get_node("Lab12")
	for actor in [level.a, level.b]:
		level.place_at_entry(actor, source, source.get_node("Entries/Start"))
		actor.global_position = source.to_global(Vector2(980, 428))
		level.previous_positions[actor] = actor.global_position
	source.write_flag(&"L2_01", true, true)
	level.get_node("Lab11/Surface/LaserMirror31").use(source)
	level.select_side(2)
	Input.action_press("right")
	await _frames(30)
	Input.action_release("right")
	await _frames(20)
	_check(level.residents[level.b] == target and session.read_slot(1).get("room") == LAB_FIRST, "scouting in the inner world does not move the room checkpoint")
	level.select_side(1)
	Input.action_press("right")
	await _frames(30)
	Input.action_release("right")
	await _frames(20)
	_check(level.residents[level.a] == target and session.read_slot(1).get("room") == LAB_CHECKPOINT, "crossing a room seam writes the new room checkpoint")

func _run() -> void:
	create_timer(16.0).timeout.connect(func():
		push_error("Menu regression did not complete")
		quit(1)
	)
	session = root.get_node("GameSession")
	var directory := "res://.godot/menu-test-%d" % OS.get_process_id()
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		push_error("Could not create isolated test save directory")
		quit(1)
		return
	session.data_directory = directory
	session.update_settings(session.DEFAULT_SETTINGS)
	change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	await _frames()
	_check(current_scene.get_node("Rows/Continue").disabled and _focused("New"), "first run skips disabled Continue")
	await _stick(JOY_AXIS_LEFT_Y, 1.0)
	_check(_focused("Load"), "left stick selects the next menu item")
	await _joy(JOY_BUTTON_A)
	_check(current_scene.get_node("Rows/Slot1").disabled and _focused("Back"), "controller opens Load and all empty slots are disabled")
	await _joy(JOY_BUTTON_B)
	_check(_focused("Load"), "controller back restores focus")
	await _click("Settings")
	_check(_focused("Volume"), "mouse opens Settings")
	await _joy(JOY_BUTTON_DPAD_LEFT)
	_check(is_equal_approx(AudioServer.get_bus_volume_linear(0), 0.75), "controller adjusts actual master audio volume")
	await _joy(JOY_BUTTON_DPAD_DOWN)
	await _joy(JOY_BUTTON_A)
	await _joy(JOY_BUTTON_DPAD_DOWN)
	await _joy(JOY_BUTTON_A)
	var config := ConfigFile.new()
	_check(config.load(directory.path_join("settings.cfg")) == OK and config.get_value("settings", "fullscreen") and not config.get_value("settings", "particles"), "fullscreen and particles settings are stored")
	_check(not current_scene.get_node("Particles").emitting, "menu particles stop immediately")
	await _click("Controls")
	await _click("Keyboard")
	_check(not current_scene.get_node("Rows/jump").text.contains(" / A"), "keyboard page lists only keyboard and mouse")
	await _click("jump")
	await _key(KEY_E)
	_check(current_scene.get_node("Message").text.contains("跳过剧情"), "binding conflict identifies the reserved action")
	await _key(KEY_J)
	var binding_file := ConfigFile.new()
	_check(binding_file.load(directory.path_join("bindings.cfg")) == OK and binding_file.get_value("keyboard", "jump") == "key/%d" % KEY_J, "keyboard remap persists")
	var mapped := InputEventKey.new()
	mapped.physical_keycode = KEY_J
	_check(mapped.is_action("jump", true), "new key reaches the gameplay action map")
	await _key(KEY_ESCAPE)
	await _click("Gamepad")
	await _click("jump")
	await _joy(JOY_BUTTON_RIGHT_STICK)
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_RIGHT_STICK
	_check(pad.is_action("jump", true) and mapped.is_action("jump", true), "pad remap keeps the keyboard binding")
	InputMap.action_erase_events("jump")
	session._load_bindings()
	_check(pad.is_action("jump", true) and mapped.is_action("jump", true), "both remaps reload from disk")
	await _key(KEY_ESCAPE)
	await _key(KEY_ESCAPE)
	await _click("Defaults")
	_check(not mapped.is_action("jump", true) and not pad.is_action("jump", true), "restore defaults resets both device maps")
	_check(current_scene.get_node("Particles").emitting and session.settings == session.DEFAULT_SETTINGS, "restoring defaults applies every setting")
	await _key(KEY_ESCAPE)
	await _click("New")
	await _joy(JOY_BUTTON_A)
	_check(current_scene.scene_file_path == OPENING and session.read_slot(1).get("level") == OPENING, "new game enters the living chapter and writes slot 1")

	await _skip_film()
	var level = current_scene
	var start_x: float = level.a.global_position.x
	await _stick(JOY_AXIS_LEFT_X, 0.9)
	_check(level.a.global_position.x > start_x, "gameplay receives horizontal stick input")
	await _joy(JOY_BUTTON_START)
	_check(paused and _focused("Continue"), "Start opens a real pause overlay")
	await _joy(JOY_BUTTON_B)
	_check(not paused and level.a.dash_time == 0.0, "B resumes gameplay from pause without triggering dash")
	var room = level.active
	room.write_flag(&"restart_test_local",true,false)
	level.rooms[1].write_flag(&"restart_test_floor",true,true)
	room.write_flag(&"restart_test_here",true,true)
	await _key(KEY_ESCAPE)
	await _key(KEY_DOWN)
	_check(_focused("RestartRoom"), "pause offers restart for this room")
	await _key(KEY_ENTER)
	await _frames(5)
	_check(not paused and level.active == room and not room.flag_on("restart_test_local") and room.flag_on("restart_test_floor") and not room.flag_on("restart_test_here"), "restart clears the room and preserves chapter progress")
	_check(level.a.global_position.distance_to(room.get_node("Entries/Start/A").global_position) < 3 and level.b.global_position.distance_to(room.get_node("Entries/Start/B").global_position) < 3, "restart places both actors at the room entrance")

	var door = DOOR.instantiate()
	door.position = level.active.get_node("Surface").to_local(level.a.global_position)
	level.active.get_node("Surface").add_child(door)
	level.active.floor_doors.append(door)
	await _frames(12)
	_check(paused and level.memory.scene_index == 1 and level.memory.film.is_playing(), "a floor door plays the first transition")
	await _skip_film()
	_check(current_scene.scene_file_path == LAB and session.read_slot(1).get("room") == LAB_FIRST, "a FloorDoor follows Next Floor and saves its first room")
	await _cross_lab_seam(current_scene)
	var last_updated: float = session.read_slot(1).updated
	await _key(KEY_F4)
	_check(current_scene.active.scene_file_path == LAB_FIRST and session.read_slot(1).get("room") == LAB_CHECKPOINT and session.read_slot(1).updated == last_updated, "F4 resets the current floor and preserves the stored room checkpoint")

	await _key(KEY_ESCAPE)
	await _joy(JOY_BUTTON_DPAD_DOWN)
	await _joy(JOY_BUTTON_DPAD_DOWN)
	await _joy(JOY_BUTTON_DPAD_DOWN)
	await _joy(JOY_BUTTON_A)
	_check(paused and _focused("Cancel"), "return to title requires confirmation")
	await _joy(JOY_BUTTON_DPAD_DOWN)
	await _joy(JOY_BUTTON_A)
	_check(not paused and current_scene.scene_file_path == TITLE and session.active_slot == 0, "return to title clears the session and unpauses")
	await _click("New")
	await _click("Slot1")
	_check(_focused("Cancel") and session.read_slot(1).get("level") == LAB, "existing slot requires overwrite confirmation")
	await _joy(JOY_BUTTON_B)
	_check(_focused("Slot1") and session.read_slot(1).get("level") == LAB, "cancelling overwrite preserves existing progress")
	await _click("Slot2")
	_check(session.latest_slot() == 2 and session.read_slot(2).get("level") == OPENING, "second slot starts an independent game")
	session.return_to_title()
	await _frames()
	await _joy(JOY_BUTTON_A)
	_check(current_scene.scene_file_path == OPENING and session.active_slot == 2, "Continue resumes the most recent valid slot")
	session.return_to_title()
	await _frames()
	await _click("Load")
	_check(current_scene.get_node("Rows/Slot1").text.contains("一束光两扇门"), "the load menu identifies the saved room")
	await _click("Slot1")
	level = current_scene
	room = level.active
	_check(level.scene_file_path == LAB and room.scene_file_path == LAB_CHECKPOINT and session.active_slot == 1 and session.latest_slot() == 1, "Load resumes the selected room and marks its slot recent")
	_check(level.residents[level.a] == room and level.residents[level.b] == room and level.a.global_position.distance_to(room.get_node("Entries/Start/A").global_position) < 3 and level.b.global_position.distance_to(room.get_node("Entries/Start/B").global_position) < 3, "both actors resume at the saved room entrance")
	await _frames(8)
	_check(room.flag_on("L2_01") and room.flag_on("neighbor_ray"), "saved floor progress and the upstream mirror feed are restored")
	session.return_to_title()
	await _frames()
	await _click("New")
	await _click("Slot1")
	await _click("Confirm")
	_check(current_scene.scene_file_path == OPENING and session.read_slot(1).get("level") == OPENING, "confirming overwrite replaces the slot with the opening checkpoint")
	session.return_to_title()
	await _frames()

	var unavailable := directory.path_join("unavailable")
	session.data_directory = unavailable
	await _click("New")
	await _click("Slot3")
	_check(current_scene.scene_file_path == OPENING and not session.checkpoint_error.is_empty(), "an unwritable checkpoint reports the error and keeps the game playable")
	await _skip_film()
	DirAccess.make_dir_absolute(unavailable)
	await _joy(JOY_BUTTON_START)
	await _joy(JOY_BUTTON_DPAD_UP)
	_check(_focused("RetrySave"), "pause offers retry after a failed checkpoint")
	await _joy(JOY_BUTTON_A)
	_check(session.checkpoint_error.is_empty() and session.read_slot(3).get("level") == OPENING, "retry saves the checkpoint after storage becomes available")
	session.return_to_title()
	session.data_directory = directory
	DirAccess.remove_absolute(unavailable.path_join("slot_3.cfg"))
	DirAccess.remove_absolute(unavailable)
	await _frames()

	await _click("Quit")
	_check(_focused("Cancel"), "quit requires confirmation")
	await _joy(JOY_BUTTON_B)
	_check(_focused("Quit"), "quit can be cancelled")

	var skip_key := InputEventKey.new()
	skip_key.physical_keycode = KEY_E
	skip_key.pressed = true
	var skip_button := InputEventJoypadButton.new()
	skip_button.button_index = JOY_BUTTON_Y
	skip_button.pressed = true
	for press in [skip_key, skip_button]:
		var matches := InputMap.get_actions().filter(func(action): return press.is_action(action, true))
		_check(matches == [&"skip_cutscene"], "reserved input has no collision: " + press.as_text())
	var bindings := {
		JOY_BUTTON_A: &"jump",
		JOY_BUTTON_B: &"dash",
		JOY_BUTTON_X: &"interact",
		JOY_BUTTON_RIGHT_SHOULDER: &"crouch",
		JOY_BUTTON_LEFT_SHOULDER: &"turn",
	}
	for button in bindings:
		var press := InputEventJoypadButton.new()
		press.button_index = button
		press.pressed = true
		_check(press.is_action(bindings[button], true), "controller input maps to " + bindings[button])

	var old_save := ConfigFile.new()
	old_save.set_value("checkpoint", "version", 1)
	old_save.set_value("checkpoint", "updated", 1.0)
	for old_path: String in session.PREVIOUS_CHECKPOINTS:
		old_save.set_value("checkpoint", "level", old_path)
		old_save.save(directory.path_join("slot_3.cfg"))
		_check(session.read_slot(3).get("level") == session.PREVIOUS_CHECKPOINTS[old_path], "legacy checkpoint maps to its configured floor")
	var story_lab := "res://floors/story/lab/Chapter.tscn"
	old_save.set_value("checkpoint", "level", story_lab)
	old_save.save(directory.path_join("slot_3.cfg"))
	_check(session.launch(3, false) == OK, "load an existing story slot")
	await scene_changed
	_check(current_scene.scene_file_path == story_lab and not paused, "story save resumes in its original chapter")
	_check(current_scene.active.scene_file_path == current_scene.map.first_room and session.read_slot(3).get("room") == current_scene.map.first_room, "a legacy floor-only save upgrades at the first room")
	session.return_to_title()
	await scene_changed
	old_save.set_value("checkpoint", "level", session.COURSE_FLOORS.back())
	for old_room in session.REMOVED_FINAL_ROOMS:
		old_save.set_value("checkpoint", "room", old_room)
		old_save.save(directory.path_join("slot_3.cfg"))
		var departure: Dictionary = session.read_slot(3)
		_check(departure.get("room") == session.DEPARTURE_ROOM and departure.get("play_ending"), "a removed room checkpoint points to the ending")
	_check(session.launch(3, false) == OK, "a save in a removed room can continue")
	await scene_changed
	_check(paused and current_scene.memory.scene_index == 4, "continuing from a removed room starts the existing ending")
	var recorded := ConfigFile.new()
	recorded.load(directory.path_join("slot_3.cfg"))
	_check(recorded.get_value("checkpoint", "room") == session.REMOVED_FINAL_ROOMS.back(), "opening the ending preserves the saved checkpoint")
	session.return_to_title()
	await scene_changed
	_check(current_scene.has_node("Rows/SelectRoom") == session.room_selection_enabled, "selection follows the launcher")
	if session.room_selection_enabled:
		await _check_room_selection()
	for filename in DirAccess.get_files_at(directory):
		DirAccess.remove_absolute(directory.path_join(filename))
	DirAccess.remove_absolute(directory)
	if errors:
		quit(1)
		return
	await _click("Quit")
	current_scene.get_node("Rows/Confirm").pressed.emit()
