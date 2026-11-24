class_name TurnBindings
extends RefCounted

const ACTIONS := {
	"left": "向左", "right": "向右", "jump": "跳跃", "dash": "冲刺",
	"interact": "交互 / 收起记录", "turn": "交接控制", "crouch": "下蹲", "climb_up": "向上攀爬",
	"reset": "重试房间", "reset_level": "重开关卡", "inspect_state": "查看状态", "skip_cutscene": "跳过剧情",
	"pause_game": "暂停",
}
const BUTTONS := ["A", "B", "X", "Y", "Back", "Guide", "Start", "LS", "RS", "LB", "RB", "方向键 ↑", "方向键 ↓", "方向键 ←", "方向键 →"]
static var using_pad := false
static var revision := 0

static func is_pad(event: InputEvent) -> bool:
	return event is InputEventJoypadMotion or event is InputEventJoypadButton

static func encode(event: InputEvent) -> String:
	if event is InputEventKey:
		return "key/%d" % (event.physical_keycode if event.physical_keycode else event.keycode)
	if event is InputEventMouseButton:
		return "mouse/%d" % event.button_index
	if event is InputEventJoypadButton:
		return "pad/%d" % event.button_index
	if event is InputEventJoypadMotion:
		return "axis/%d/%d" % [event.axis, signi(roundi(event.axis_value))]
	return ""

static func decode(code: String) -> InputEvent:
	var parts := code.split("/")
	if parts.size() < 2 or not parts[1].is_valid_int():
		return null
	var value := parts[1].to_int()
	match parts[0]:
		"key":
			if value <= 0:
				return null
			var e := InputEventKey.new()
			e.physical_keycode = value
			return e
		"mouse":
			if value < 1 or value > MOUSE_BUTTON_XBUTTON2:
				return null
			var e := InputEventMouseButton.new()
			e.button_index = value
			return e
		"pad":
			if value < 0 or value >= JOY_BUTTON_MAX:
				return null
			var e := InputEventJoypadButton.new()
			e.device = -1
			e.button_index = value
			return e
		"axis":
			if value < 0 or value >= JOY_AXIS_MAX:
				return null
			if parts.size() != 3 or parts[2] not in ["1", "-1"]:
				return null
			var e := InputEventJoypadMotion.new()
			e.device = -1
			e.axis = value
			e.axis_value = parts[2].to_float()
			return e
	return null

static func label(event: InputEvent) -> String:
	if event is InputEventKey:
		if DisplayServer.get_name() == "headless":
			return OS.get_keycode_string(event.physical_keycode if event.physical_keycode else event.keycode)
		var key: Key = DisplayServer.keyboard_get_keycode_from_physical(event.physical_keycode) if event.physical_keycode else event.keycode
		return OS.get_keycode_string(key if key else event.physical_keycode)
	if event is InputEventMouseButton:
		return "鼠标 %d" % event.button_index
	if event is InputEventJoypadButton and event.button_index < BUTTONS.size():
		return BUTTONS[event.button_index]
	if event is InputEventJoypadMotion:
		match event.axis:
			JOY_AXIS_LEFT_X: return "左摇杆 ←" if event.axis_value < 0 else "左摇杆 →"
			JOY_AXIS_LEFT_Y: return "左摇杆 ↑" if event.axis_value < 0 else "左摇杆 ↓"
			JOY_AXIS_RIGHT_X: return "右摇杆 ←" if event.axis_value < 0 else "右摇杆 →"
			JOY_AXIS_RIGHT_Y: return "右摇杆 ↑" if event.axis_value < 0 else "右摇杆 ↓"
			JOY_AXIS_TRIGGER_LEFT: return "LT"
			JOY_AXIS_TRIGGER_RIGHT: return "RT"
	return event.as_text()

static func display(action: String, pad: bool, all := true) -> String:
	var names := PackedStringArray()
	for event in InputMap.action_get_events(action):
		if is_pad(event) == pad:
			names.append(label(event))
			if not all:
				break
	return "未绑定" if names.is_empty() else " / ".join(names)

static func hint(action: String) -> String:
	return "[" + display(action, using_pad, false) + "]"

static func assign(action: String, event: InputEvent) -> void:
	for old in InputMap.action_get_events(action):
		if is_pad(old) == is_pad(event):
			InputMap.action_erase_event(action, old)
	InputMap.action_add_event(action, event)
	revision += 1

static func format_hints(message: String) -> String:
	for action: String in ACTIONS:
		var token := "{" + action + "}"
		if message.contains(token):
			message = message.replace(token, hint(action))
	return message
