extends ColorRect

const Bindings = preload("res://main_menu/bindings.gd")
const OPEN = preload("res://assets/audio/sfx/mechanisms/record/open/cue.wav")
const CLOSE = preload("res://assets/audio/sfx/mechanisms/record/close/cue.wav")
const SINGLE_PORTRAIT = preload("res://assets/art/interface/dialogue_single.png")
const PAIRED_PORTRAIT = preload("res://assets/art/interface/dialogue_pair.png")
const XU_HENG_SPEAKERS := ["许衡", "我", "表侧许衡", "表侧的我"]
const OTHER_SELF_SPEAKERS := ["另一位面的许衡", "另一位面的我", "另一个我", "里侧许衡", "里侧的我"]
const LINE_HEIGHT := 24.0
const HOLD_DELAY := 0.38
const REPEAT_DELAY := 0.14
const STICK_ENGAGE := 0.55
const STICK_RELEASE := 0.30
@onready var default_stamp: String = $Stamp.text
var entrance: Tween
var content := ""
var last_device := false
var binding_revision := -1
var held_direction := 0
var held_stick_device := -1
var repeat_left := 0.0
var wheel_left := 0.0

func present(message: String, stamp := "") -> void:
	if entrance and entrance.is_running():
		entrance.custom_step(1)
	held_direction = 0
	held_stick_device = -1
	wheel_left = 0.0
	content = message
	$Portrait.texture = portrait_for(message)
	$Stamp.text = default_stamp if stamp.is_empty() else stamp
	$Text.get_v_scroll_bar().value = 0
	refresh_text()
	show()
	modulate.a = 0
	var start := Vector2(0, 12)
	var parts := [$Paper, $Text, $Stamp, $Rule, $Page, $CloseHint, $Portrait]
	for part in parts:
		part.position += start
	entrance = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	entrance.tween_property(self, "modulate:a", 1.0, 0.2)
	for part in parts:
		entrance.tween_property(part, "position:y", part.position.y - start.y, 0.22)
	$Sound.stream = OPEN
	$Sound.play()

func portrait_for(message: String) -> Texture2D:
	var xu_heng_spoke := false
	var other_self_spoke := false
	for line in message.split("\n", false):
		var parts := line.replace("　", " ").replace("：", ":").split(":", true, 1)
		if parts.size() != 2 or parts[1].strip_edges().is_empty():
			continue
		var speaker := parts[0].strip_edges()
		xu_heng_spoke = xu_heng_spoke or speaker in XU_HENG_SPEAKERS
		other_self_spoke = other_self_spoke or speaker in OTHER_SELF_SPEAKERS
		if xu_heng_spoke and other_self_spoke:
			return PAIRED_PORTRAIT
	return SINGLE_PORTRAIT

func dismiss() -> void:
	if entrance and entrance.is_running():
		entrance.custom_step(1)
	hide()
	$Sound.stream = CLOSE
	$Sound.play()

func refresh_text() -> void:
	last_device = Bindings.using_pad
	binding_revision = Bindings.revision
	var formatted: String = Bindings.format_hints(content)
	if formatted != $Text.text:
		var bar: VScrollBar = $Text.get_v_scroll_bar()
		var previous := bar.value
		$Text.text = formatted
		bar.value = previous
	$CloseHint.text = Bindings.hint("interact") + " 收起"

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if last_device != Bindings.using_pad or binding_revision != Bindings.revision:
		refresh_text()
	var bar: VScrollBar = $Text.get_v_scroll_bar()
	$Page.text = ("十字键 / 左摇杆 ↑ ↓" if last_device else "↑ ↓ / 滚轮") + "  逐行阅读" if bar.max_value > bar.page + 1 else ""
	wheel_left = maxf(0.0, wheel_left - delta)
	if held_direction != 0:
		if not direction_is_held():
			held_direction = 0
			return
		repeat_left -= delta
		if repeat_left <= 0:
			bar.value += held_direction * LINE_HEIGHT
			repeat_left = REPEAT_DELAY

func direction_is_held() -> bool:
	if held_stick_device >= 0:
		return Input.get_joy_axis(held_stick_device, JOY_AXIS_LEFT_Y) * held_direction > STICK_RELEASE
	return Input.is_action_pressed("ui_down" if held_direction > 0 else "ui_up")

func scroll_direction(direction: int, stick_device := -1) -> void:
	if held_direction != direction:
		var bar: VScrollBar = $Text.get_v_scroll_bar()
		bar.value += direction * LINE_HEIGHT
		repeat_left = HOLD_DELAY
	held_direction = direction
	held_stick_device = stick_device

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var bar: VScrollBar = $Text.get_v_scroll_bar()
	var amount := 0.0
	if event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_UP]:
		if event.pressed:
			amount = (1 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1) * clampf(event.factor, 0.0, 1.0)
	elif event is InputEventPanGesture:
		amount = clampf(event.delta.y, -1.0, 1.0)
	elif event is InputEventJoypadMotion and event.axis == JOY_AXIS_LEFT_Y:
		if absf(event.axis_value) >= STICK_ENGAGE:
			Bindings.using_pad = true
			scroll_direction(1 if event.axis_value > 0.0 else -1, event.device)
		elif event.device == held_stick_device and event.axis_value * held_direction <= STICK_RELEASE:
			held_direction = 0
			held_stick_device = -1
		get_viewport().set_input_as_handled()
		return
	elif event.is_action("ui_down") or event.is_action("ui_up"):
		Bindings.using_pad = Bindings.is_pad(event)
		var direction := 1 if event.is_action("ui_down") else -1
		if event.is_pressed() and not event.is_echo():
			scroll_direction(direction)
		elif not event.is_pressed() and held_stick_device < 0 and held_direction == direction:
			held_direction = 0
		get_viewport().set_input_as_handled()
		return
	else:
		return
	Bindings.using_pad = false
	if amount != 0 and wheel_left <= 0:
		bar.value += amount * LINE_HEIGHT
		wheel_left = 0.09
	get_viewport().set_input_as_handled()
