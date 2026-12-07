extends Node

const Bindings = preload("res://main_menu/bindings.gd")

signal settings_changed

const MENU_SCENE := "res://main_menu/MainMenu.tscn"
const FIRST_LEVEL := "res://floors/01_living/Living.tscn"
const COURSE_FLOORS := [
	FIRST_LEVEL, "res://floors/02_lab/Lab.tscn", "res://floors/03_storage/Storage.tscn",
	"res://floors/04_lab_return/LabReturn.tscn",
]
const FLOOR_NAMES := {
	FIRST_LEVEL: "一层 · 生活区",
	"res://floors/02_lab/Lab.tscn": "二层 · 实验区",
	"res://floors/03_storage/Storage.tscn": "三层 · 仓库区",
	"res://floors/04_lab_return/LabReturn.tscn": "第四层 · 异变实验区",
	"res://floors/story/living/Chapter.tscn": "一层 · 生活区",
	"res://floors/story/lab/Chapter.tscn": "二层 · 实验区",
	"res://floors/story/storage/Chapter.tscn": "三层 · 仓库区",
	"res://floors/story/return_lab/Chapter.tscn": "重返二层 · 异变实验区",
}
const PREVIOUS_CHECKPOINTS := {
	"res://scenes/levels/RelayCircuit.tscn": FIRST_LEVEL,
}
const DEPARTURE_ROOM := "res://floors/04_lab_return/LabReturn17.tscn"
const REMOVED_FINAL_ROOMS := [
	"res://floors/04_lab_return/LabReturnAnnex12.tscn",
	"res://floors/04_lab_return/LabReturn21.tscn",
	"res://floors/04_lab_return/LabReturn22.tscn",
	"res://floors/04_lab_return/LabReturn25.tscn",
	"res://floors/04_lab_return/LabReturn26.tscn",
]
const SLOT_COUNT := 3
const SAVE_VERSION := 1
const DEFAULT_SETTINGS := {"volume": 80, "fullscreen": false, "particles": true}

var settings := DEFAULT_SETTINGS.duplicate()
var data_directory := "user://"
var active_slot := 0
var room_selection_enabled := "--select-room" in OS.get_cmdline_user_args()
var selected_start_room := ""
var checkpoint_error := ""
var _checkpoint_level := ""
var _current_checkpoint := ""
var _pending_checkpoint := {}
var _confirmed_at := 0.0
var _menu_audio: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().scene_changed.connect(_on_scene_changed)
	var file := ConfigFile.new()
	if file.load(data_directory.path_join("settings.cfg")) == OK:
		var volume: Variant = file.get_value("settings", "volume", settings.volume)
		var fullscreen: Variant = file.get_value("settings", "fullscreen", settings.fullscreen)
		var particles: Variant = file.get_value("settings", "particles", settings.particles)
		if volume is int:
			settings.volume = clampi(volume, 0, 100)
		if fullscreen is bool:
			settings.fullscreen = fullscreen
		if particles is bool:
			settings.particles = particles
	_load_bindings()
	_apply_settings()
	if DisplayServer.get_name() == "headless":
		return
	_menu_audio = AudioStreamPlayer.new()
	_menu_audio.stream = load("res://assets/audio/menu/confirm.wav")
	_menu_audio.volume_db = -10.0
	add_child(_menu_audio)

func play_menu_sound() -> void:
	if _menu_audio:
		_menu_audio.play()

func update_settings(values: Dictionary) -> Error:
	for key in values:
		settings[key] = values[key]
	_apply_settings()
	settings_changed.emit()
	var file := ConfigFile.new()
	for key in DEFAULT_SETTINGS:
		file.set_value("settings", key, settings[key])
	return _write(file, data_directory.path_join("settings.cfg"))

func _apply_settings() -> void:
	AudioServer.set_bus_volume_linear(0, settings.volume / 100.0)
	if DisplayServer.get_name() != "headless":
		var mode := Window.MODE_FULLSCREEN if settings.fullscreen else Window.MODE_WINDOWED
		if get_window().mode != mode:
			get_window().mode = mode

func _slot_path(slot: int) -> String:
	return data_directory.path_join("slot_%d.cfg" % slot)

func slot_exists(slot: int) -> bool:
	return FileAccess.file_exists(_slot_path(slot))

func read_slot(slot: int, with_room := true) -> Dictionary:
	if slot < 1 or slot > SLOT_COUNT:
		return {}
	var file := ConfigFile.new()
	if file.load(_slot_path(slot)) != OK or file.get_value("checkpoint", "version", 0) != SAVE_VERSION:
		return {}
	var level: Variant = file.get_value("checkpoint", "level", "")
	if level is String:
		level = PREVIOUS_CHECKPOINTS.get(level, level)
	var updated: Variant = file.get_value("checkpoint", "updated", 0.0)
	if not level is String or not FLOOR_NAMES.has(level) or not ResourceLoader.exists(level, "PackedScene"):
		return {}
	if not (updated is float or updated is int) or not is_finite(float(updated)) or updated <= 0:
		return {}
	var info := {"level": level, "updated": float(updated)}
	if not with_room:
		return info
	var room: Variant = file.get_value("checkpoint", "room", "")
	if room is String and not room.is_empty():
		var room_names := _floor_rooms(level)
		if level == COURSE_FLOORS.back() and room in REMOVED_FINAL_ROOMS:
			info.room = DEPARTURE_ROOM
			info.room_title = "登艇结局"
			info.room_number = room_names.keys().find(DEPARTURE_ROOM) + 1
			info.play_ending = true
			return info
		if room_names.has(room):
			info.room = room
			info.room_title = room_names[room]
			info.room_number = room_names.keys().find(room) + 1
			for key in ["flags", "mirrors"]:
				var value: Variant = file.get_value("checkpoint", key, {})
				if value is Dictionary:
					info[key] = value
	return info

func latest_slot() -> int:
	var latest := 0
	var latest_time := 0.0
	for slot in range(1, SLOT_COUNT + 1):
		var info := read_slot(slot, false)
		if info.get("updated", 0.0) > latest_time:
			latest = slot
			latest_time = info.updated
	return latest

func course_rooms(floor_path: String) -> Dictionary:
	return _floor_rooms(floor_path) if floor_path in COURSE_FLOORS else {}

func _floor_rooms(floor_path: String) -> Dictionary:
	var result := {}
	var scene: PackedScene = load(floor_path)
	if scene == null:
		return result
	var layout := scene.get_state()
	for i in layout.get_node_count():
		var room := layout.get_node_instance(i)
		if room == null or room.resource_path.get_base_dir() != floor_path.get_base_dir():
			continue
		var state := room.get_state()
		for j in state.get_node_property_count(0):
			if state.get_node_property_name(0, j) == &"title":
				result[room.resource_path] = state.get_node_property_value(0, j)
				break
	return result

func launch(slot: int, new_game: bool, floor_path := "", room_path := "") -> Error:
	if slot < 1 or slot > SLOT_COUNT or active_slot != 0 or floor_path.is_empty() != room_path.is_empty():
		return ERR_INVALID_PARAMETER
	var checkpoint := {} if new_game else read_slot(slot)
	var level: String = FIRST_LEVEL if new_game else checkpoint.get("level", "")
	if not floor_path.is_empty():
		if not new_game or not room_selection_enabled or not course_rooms(floor_path).has(room_path):
			return ERR_INVALID_PARAMETER
		level = floor_path
	if level.is_empty():
		return ERR_FILE_CORRUPT
	var error := get_tree().change_scene_to_file(level)
	if error == OK:
		selected_start_room = room_path
		_pending_checkpoint = checkpoint
		get_tree().set_meta("story_opening", new_game and level == FIRST_LEVEL)
		active_slot = slot
		_checkpoint_level = ""
		_current_checkpoint = ""
		checkpoint_error = ""
	return error

func _on_scene_changed() -> void:
	var level := get_tree().current_scene
	if active_slot == 0 or level == null or not FLOOR_NAMES.has(level.scene_file_path) or level.active == null:
		return
	level.checkpoint_reached.connect(save_checkpoint)
	_current_checkpoint = ""
	# F4 reloads the scene for practice without overwriting the stored room.
	if level.scene_file_path == _checkpoint_level:
		return
	_checkpoint_level = level.scene_file_path
	var play_ending: bool = _pending_checkpoint.get("play_ending", false)
	if _pending_checkpoint.has("room"):
		level.restore_checkpoint(_pending_checkpoint)
	_pending_checkpoint = {}
	if play_ending:
		level.advance_floor()
		return
	save_checkpoint()

func save_checkpoint() -> void:
	var level := get_tree().current_scene
	if active_slot == 0 or level == null or level.scene_file_path != _checkpoint_level:
		return
	var room: Node2D = level.residents.get(level.a)
	if room == null or room.scene_file_path == _current_checkpoint:
		return
	var progress: Dictionary = level.checkpoint_progress(room)
	var previous_time: float = read_slot(latest_slot(), false).get("updated", 0.0)
	_confirmed_at = maxf(Time.get_unix_time_from_system(), maxf(previous_time, _confirmed_at) + 0.001)
	var file := ConfigFile.new()
	file.set_value("checkpoint", "version", SAVE_VERSION)
	file.set_value("checkpoint", "level", level.scene_file_path)
	file.set_value("checkpoint", "room", room.scene_file_path)
	file.set_value("checkpoint", "flags", progress.flags)
	file.set_value("checkpoint", "mirrors", progress.mirrors)
	file.set_value("checkpoint", "updated", _confirmed_at)
	if _write(file, _slot_path(active_slot)) != OK:
		checkpoint_error = "自动存档失败。请检查存档目录后重试。"
		level.active.tell(checkpoint_error)
		return
	checkpoint_error = ""
	_current_checkpoint = room.scene_file_path

func _write(file: ConfigFile, path: String) -> Error:
	var temporary := path + ".%d.tmp" % OS.get_process_id()
	var output := FileAccess.open(temporary, FileAccess.WRITE)
	if output == null:
		return FileAccess.get_open_error()
	output.store_string(file.encode_to_text())
	output.flush()
	var error := output.get_error()
	output.close()
	if error == OK:
		error = DirAccess.rename_absolute(temporary, path)
	if error != OK:
		DirAccess.remove_absolute(temporary)
	return error

func return_to_title() -> Error:
	var error := get_tree().change_scene_to_file(MENU_SCENE)
	if error == OK:
		get_tree().paused = false
		active_slot = 0
		_checkpoint_level = ""
		_current_checkpoint = ""
		_pending_checkpoint = {}
		checkpoint_error = ""
		if get_tree().has_meta("turn_run"):
			get_tree().remove_meta("turn_run")
	return error

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause_game") or event.is_echo():
		return
	var level := get_tree().current_scene
	if level == null or get_tree().paused or not level.has_method("restart_current_room"):
		return
	var room = level.active if level.has_method("select_side") else level
	if room == null or room.busy:
		return
	get_viewport().set_input_as_handled()
	_open_pause.call_deferred(level, room)

func _open_pause(level: Node, room: Node) -> void:
	if not is_instance_valid(level) or get_tree().current_scene != level or get_tree().paused or room.busy:
		return
	var layer := CanvasLayer.new()
	layer.name = "PauseMenu"
	layer.layer = 30
	layer.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	var menu = load(MENU_SCENE).instantiate()
	menu.in_game = true
	layer.add_child(menu)
	menu.resume_requested.connect(func(restart_room: bool):
		# B also triggers dash. Let the paused physics tick consume that input.
		await get_tree().physics_frame
		await get_tree().process_frame
		layer.queue_free()
		get_tree().paused = false
		if restart_room:
			level.restart_current_room()
	)
	get_tree().paused = true
	level.add_child(layer)

func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.55):
		Bindings.using_pad = true
	elif event is InputEventKey or event is InputEventMouseButton or (event is InputEventMouseMotion and event.relative.length_squared() > 0):
		Bindings.using_pad = false

func _load_bindings() -> void:
	var file := ConfigFile.new()
	if file.load(data_directory.path_join("bindings.cfg")) != OK:
		return
	for section in ["keyboard", "controller"]:
		if not file.has_section(section):
			continue
		for action in file.get_section_keys(section):
			var code: Variant = file.get_value(section, action)
			if action not in Bindings.ACTIONS or not code is String:
				continue
			var event := Bindings.decode(code)
			if event and Bindings.is_pad(event) == (section == "controller"):
				Bindings.assign(action, event)

func bind_action(action: String, event: InputEvent) -> String:
	var code := Bindings.encode(event)
	for other in Bindings.ACTIONS:
		if other != action:
			for assigned in InputMap.action_get_events(other):
				if Bindings.encode(assigned) == code:
					return "已用于「%s」，请选择其他键。" % Bindings.ACTIONS[other]
	var path := data_directory.path_join("bindings.cfg")
	var file := ConfigFile.new()
	if FileAccess.file_exists(path) and file.load(path) != OK:
		return "无法读取键位设置。"
	file.set_value("controller" if Bindings.is_pad(event) else "keyboard", action, code)
	if _write(file, path) != OK:
		return "无法保存键位设置。"
	Bindings.assign(action, Bindings.decode(code))
	return ""

func reset_bindings() -> Error:
	var error := _write(ConfigFile.new(), data_directory.path_join("bindings.cfg"))
	if error == OK:
		Bindings.revision += 1
		for action in Bindings.ACTIONS:
			InputMap.action_erase_events(action)
			for event in ProjectSettings.get_setting("input/" + action).events:
				InputMap.action_add_event(action, event)
	return error
