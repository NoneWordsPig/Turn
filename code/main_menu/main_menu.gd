extends Control

signal resume_requested(restart_room: bool)

const Bindings = preload("res://main_menu/bindings.gd")
var _pad := false
var _binding_page := 0
var _capture := ""

enum Page { HOME, NEW, LOAD, SETTINGS, CONTROLS, BINDINGS, OVERWRITE, RETURN, QUIT, SELECT_ROOM }

var in_game := false
var _page := Page.HOME
var _home_focus := "Continue"
var _pending_slot := 0
var _selected_floor := ""
var _selected_room := ""
var _busy := false
var _controls: Array[Control] = []

@onready var _rows: VBoxContainer = $Rows
@onready var _message: Label = $Message
@onready var _particles: CPUParticles2D = $Particles

func _ready() -> void:
	if in_game:
		$Backdrop.hide()
		$Scrim.hide()
		$PauseShade.show()
		$Wordmark.text = "暂停"
		$Wordmark.remove_theme_font_override("font")
		$Wordmark.add_theme_font_size_override("font_size", 72)
		$Subtitle.text = "存档 %02d" % GameSession.active_slot if GameSession.active_slot else "关卡试玩"
	GameSession.settings_changed.connect(_update_particles)
	_update_particles()
	_show_home()

func _process(_delta: float) -> void:
	$InputLegend.text = "方向键 / 左摇杆  选择     A  确认     B  返回" if (_pad if _page == Page.BINDINGS else Bindings.using_pad) else "↑ ↓  选择     Enter  确认     Esc  返回"
	var focus := get_viewport().gui_get_focus_owner()
	var visible_focus := focus != null and _rows.is_ancestor_of(focus)
	$FocusGlow.visible = visible_focus
	if visible_focus:
		$FocusGlow.global_position = Vector2(_rows.global_position.x - 12, focus.global_position.y + focus.size.y * 0.5 - 26).round()

func _unhandled_input(event: InputEvent) -> void:
	if _busy or event.is_echo():
		return
	if event.is_action_pressed("ui_cancel") or (in_game and event.is_action_pressed("pause_game")):
		get_viewport().set_input_as_handled()
		_back()

func _update_particles() -> void:
	var enabled: bool = not in_game and GameSession.settings.particles
	_particles.emitting = enabled
	_particles.visible = enabled

func _begin(page: Page, header := "") -> void:
	_page = page
	_message.text = ""
	_controls.clear()
	for row in _rows.get_children():
		_rows.remove_child(row)
		row.queue_free()
	if not header.is_empty():
		var heading := Label.new()
		heading.text = header
		heading.add_theme_font_size_override("font_size", 23)
		_rows.add_child(heading)

func _button(id: String, text: String, action: Callable, disabled := false, height := 44) -> Button:
	var button := Button.new()
	button.name = id
	button.text = text
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.custom_minimum_size.y = height
	button.disabled = disabled
	if not disabled:
		button.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseMotion and event.relative.length_squared() > 0:
				button.grab_focus()
		)
	_rows.add_child(button)
	if not disabled:
		_controls.append(button)
	button.pressed.connect(func():
		if not _busy:
			GameSession.play_menu_sound()
			action.call()
	)
	return button

func _focus(preferred: String = "") -> void:
	var target := _controls[0]
	for index in _controls.size():
		var control := _controls[index]
		var previous := _controls[posmod(index - 1, _controls.size())]
		var next := _controls[(index + 1) % _controls.size()]
		control.focus_neighbor_top = control.get_path_to(previous)
		control.focus_neighbor_bottom = control.get_path_to(next)
		control.focus_previous = control.focus_neighbor_top
		control.focus_next = control.focus_neighbor_bottom
		if control.name == preferred:
			target = control
	target.grab_focus()

func _show_home() -> void:
	_begin(Page.HOME)
	if in_game:
		_button("Continue", "继续游戏", _resume)
		_button("RestartRoom", "重新开始本关", _resume.bind(true))
		_button("Settings", "设置", _open_settings)
		_button("Return", "返回标题", _confirm_return)
		if not GameSession.checkpoint_error.is_empty():
			_button("RetrySave", "重试自动存档", _retry_save)
			_message.text = GameSession.checkpoint_error
	else:
		var latest := GameSession.latest_slot()
		_button("Continue", "继续游戏", _continue, latest == 0)
		_button("New", "新建游戏", func():
			_home_focus = "New"
			_selected_floor = ""
			_selected_room = ""
			_show_slots(true)
		)
		_button("Load", "载入游戏", func():
			_home_focus = "Load"
			_show_slots(false)
		)
		if GameSession.room_selection_enabled:
			_button("SelectRoom", "关卡选择", _show_room_selection)
		_button("Settings", "设置", _open_settings)
		_button("Quit", "退出游戏", _confirm_quit)
		if GameSession.room_selection_enabled:
			for button in _rows.get_children():
				button.custom_minimum_size.y = 38
	_focus(_home_focus)

func _show_room_selection() -> void:
	_home_focus = "SelectRoom"
	_begin(Page.SELECT_ROOM, "选择起始关卡")
	var floors := OptionButton.new()
	floors.name = "Floor"
	var rooms := OptionButton.new()
	rooms.name = "Room"
	for selector in [floors, rooms]:
		selector.custom_minimum_size.y = 42
		_rows.add_child(selector)
		_controls.append(selector)
	for path: String in GameSession.COURSE_FLOORS:
		floors.add_item(GameSession.FLOOR_NAMES[path])
	var refresh_rooms := func(index: int):
		_selected_floor = GameSession.COURSE_FLOORS[index]
		rooms.clear()
		var choices := GameSession.course_rooms(_selected_floor)
		for path: String in choices:
			rooms.add_item("%02d · %s" % [rooms.item_count + 1, choices[path]])
			rooms.set_item_metadata(rooms.item_count - 1, path)
			if path == _selected_room:
				rooms.select(rooms.item_count - 1)
		_selected_room = rooms.get_item_metadata(rooms.selected)
	floors.item_selected.connect(refresh_rooms)
	rooms.item_selected.connect(func(index: int): _selected_room = rooms.get_item_metadata(index))
	floors.select(maxi(0, GameSession.COURSE_FLOORS.find(_selected_floor)))
	refresh_rooms.call(floors.selected)
	_button("ChooseSlot", "选择存档位", _show_slots.bind(true))
	_button("Back", "返回", _show_home)
	_focus("Floor")

func _continue() -> void:
	var slot := GameSession.latest_slot()
	if slot == 0:
		_show_home()
		_message.text = "暂无可读取的存档。"
		return
	_launch(slot, false)

func _launch(slot: int, new_game: bool) -> void:
	if GameSession.launch(slot, new_game, _selected_floor if new_game else "", _selected_room if new_game else "") == OK:
		_busy = true
		return
	_message.text = "无法开始游戏。请返回并重新选择存档。"

func _show_slots(new_game: bool, focus_slot := 0) -> void:
	_begin(Page.NEW if new_game else Page.LOAD, "选择新游戏存档位" if new_game else "选择要读取的存档")
	for slot in range(1, GameSession.SLOT_COUNT + 1):
		var info := GameSession.read_slot(slot)
		var exists := GameSession.slot_exists(slot)
		var detail := "存档不可用" if exists else "空存档"
		if not info.is_empty():
			detail = GameSession.FLOOR_NAMES[info.level]
			if info.has("room"):
				var room_title: String = info.room_title.trim_prefix(detail + " · ")
				detail += "\n第 %02d 关  ·  %s" % [info.room_number, room_title]
		var button := _button("Slot%d" % slot, "存档 %02d  ·  %s" % [slot, detail], func():
			if new_game and GameSession.slot_exists(slot):
				_confirm_overwrite(slot)
			else:
				_launch(slot, new_game)
		, not new_game and info.is_empty(), 48)
		if info.has("room"):
			button.add_theme_font_size_override("font_size", 20)
	_button("Back", "返回", _back)
	_message.text = "进入房间时自动存档，从该房间入口继续。"
	_focus("Slot%d" % focus_slot)

func _confirm_overwrite(slot: int) -> void:
	_pending_slot = slot
	_begin(Page.OVERWRITE, "覆盖存档 %02d？" % slot)
	_description("此存档位的旧进度将被替换。")
	_button("Cancel", "取消", _back)
	_button("Confirm", "覆盖并新建游戏", func(): _launch(slot, true))
	_focus()

func _open_settings() -> void:
	_home_focus = "Settings"
	_show_settings()

func _show_settings(focus := "Volume") -> void:
	_begin(Page.SETTINGS, "设置")
	var volume_row := HBoxContainer.new()
	volume_row.custom_minimum_size.y = 33
	_rows.add_child(volume_row)
	var volume_label := Label.new()
	volume_label.custom_minimum_size.x = 146
	volume_row.add_child(volume_label)
	var slider := HSlider.new()
	slider.name = "Volume"
	slider.max_value = 100
	slider.step = 5
	slider.value = GameSession.settings.volume
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	volume_row.add_child(slider)
	_controls.append(slider)
	slider.focus_entered.connect(func(): volume_label.modulate = Color("#86ffdf"))
	slider.focus_exited.connect(func(): volume_label.modulate = Color.WHITE)
	volume_label.text = "主音量  %d%%" % slider.value
	slider.value_changed.connect(func(value: float):
		volume_label.text = "主音量  %d%%" % value
		_save_settings({"volume": roundi(value)})
	)
	slider.drag_ended.connect(func(changed: bool):
		if changed:
			GameSession.play_menu_sound()
	)
	_setting_toggle("Fullscreen", "全屏", "fullscreen", "窗口", "全屏")
	_setting_toggle("Particles", "菜单粒子", "particles", "关", "开")
	_button("Controls", "键位设置", _show_controls, false, 33)
	_button("Defaults", "恢复默认", func():
		var error := GameSession.update_settings(GameSession.DEFAULT_SETTINGS)
		_show_settings("Defaults")
		if GameSession.reset_bindings() != OK or error != OK:
			_message.text = "设置已应用，写入失败。"
	, false, 33)
	_button("Back", "返回", _show_home, false, 33)
	_focus(focus)

func _setting_toggle(id: String, title: String, key: String, off: String, on: String) -> void:
	_button(id, _setting_text(title, GameSession.settings[key], off, on), func():
		_save_settings({key: not GameSession.settings[key]})
		var control: Button = _rows.get_node(id)
		control.text = _setting_text(title, GameSession.settings[key], off, on)
	, false, 33)

func _setting_text(title: String, enabled: bool, off: String, on: String) -> String:
	return "%s  ·  %s" % [title, on if enabled else off]

func _save_settings(values: Dictionary) -> void:
	_message.text = "" if GameSession.update_settings(values) == OK else "设置已应用，写入失败。"

func _show_controls() -> void:
	_capture = ""
	_begin(Page.CONTROLS, "键位设置")
	_button("Keyboard", "键盘与鼠标", _open_bindings.bind(false))
	_button("Gamepad", "手柄", _open_bindings.bind(true))
	_button("Back", "返回设置", _back)
	_focus("Gamepad" if Bindings.using_pad else "Keyboard")

func _open_bindings(pad: bool) -> void:
	_pad = pad
	_binding_page = 0
	_show_bindings()

func _show_bindings(preferred := "") -> void:
	var pages := ceili(Bindings.ACTIONS.size() / 4.0)
	_begin(Page.BINDINGS, "%s    %d / %d" % ["手柄" if _pad else "键盘与鼠标", _binding_page + 1, pages])
	var actions := Bindings.ACTIONS.keys().slice(_binding_page * 4, _binding_page * 4 + 4)
	for action: String in actions:
		_button(action, "%s     %s" % [Bindings.ACTIONS[action], Bindings.display(action, _pad)], func():
			_capture = action
			_message.text = "推动摇杆或按下按钮。Back 取消。" if _pad else "按下键盘或鼠标键。Esc 取消。"
		, false, 33)
	_button("Next", "下一页", func():
		_binding_page = (_binding_page + 1) % pages
		_show_bindings()
	, false, 33)
	_button("Back", "返回设备选择", _show_controls, false, 33)
	_focus(preferred)

func _input(event: InputEvent) -> void:
	if _capture.is_empty():
		return
	get_viewport().set_input_as_handled()
	if event.is_echo():
		return
	if event is InputEventJoypadMotion:
		if absf(event.axis_value) < 0.75:
			return
	elif not event.is_pressed():
		return
	var action := _capture
	if (event is InputEventKey and event.keycode == KEY_ESCAPE) or (event is InputEventJoypadButton and event.button_index == JOY_BUTTON_BACK):
		_capture = ""
		_show_bindings(action)
		return
	if Bindings.is_pad(event) != _pad or Bindings.encode(event).is_empty():
		return
	var problem := GameSession.bind_action(action, event)
	if problem.is_empty():
		_capture = ""
		_show_bindings(action)
	else:
		_message.text = problem

func _description(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_constant_override("line_spacing", 4)
	_rows.add_child(label)

func _retry_save() -> void:
	GameSession.save_checkpoint()
	_show_home()
	if GameSession.checkpoint_error.is_empty():
		_message.text = "自动存档成功。"

func _confirm_return() -> void:
	_home_focus = "Return"
	_begin(Page.RETURN, "返回标题？")
	_description("下次从最近存档的房间入口继续。")
	_button("Cancel", "取消", _back)
	_button("Confirm", "返回标题", func():
		if GameSession.return_to_title() != OK:
			_message.text = "无法打开标题界面。"
	)
	_focus()

func _confirm_quit() -> void:
	_home_focus = "Quit"
	_begin(Page.QUIT, "退出《单人同行》？")
	_button("Cancel", "取消", _back)
	_button("Confirm", "退出游戏", func(): get_tree().quit())
	_focus()

func _resume(restart_room := false) -> void:
	_busy = true
	resume_requested.emit(restart_room)

func _back() -> void:
	match _page:
		Page.HOME:
			if in_game:
				_resume()
			else:
				_confirm_quit()
		Page.BINDINGS:
			_show_controls()
		Page.CONTROLS:
			_show_settings("Controls")
		Page.OVERWRITE:
			_show_slots(true, _pending_slot)
		Page.NEW:
			if _home_focus == "SelectRoom":
				_show_room_selection()
			else:
				_show_home()
		_:
			_show_home()
