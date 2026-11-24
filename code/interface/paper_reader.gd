extends ColorRect

const Bindings = preload("res://main_menu/bindings.gd")
const OPEN = preload("res://assets/audio/sfx/mechanisms/record/open/cue.wav")
const CLOSE = preload("res://assets/audio/sfx/mechanisms/record/close/cue.wav")
var entrance: Tween
var content := ""
var last_device := false
var binding_revision := -1

func present(message: String) -> void:
	content = message
	$Text.get_v_scroll_bar().value = 0
	refresh_text()
	show()
	modulate.a = 0
	var start := Vector2(0, 12)
	for part in [$Paper, $Text, $Stamp, $Rule, $Page, $CloseHint]:
		part.position += start
	if entrance:
		entrance.kill()
	entrance = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	entrance.tween_property(self, "modulate:a", 1.0, 0.2)
	for part in [$Paper, $Text, $Stamp, $Rule, $Page, $CloseHint]:
		entrance.tween_property(part, "position:y", part.position.y - start.y, 0.22)
	$Sound.stream = OPEN
	$Sound.play()

func dismiss() -> void:
	if entrance and entrance.is_running():
		entrance.custom_step(1)
	hide()
	$Sound.stream = CLOSE
	$Sound.play()

func refresh_text() -> void:
	last_device = Bindings.using_pad
	binding_revision = Bindings.revision
	$Text.text = Bindings.format_hints(content)
	$CloseHint.text = Bindings.hint("interact") + " 收起"

func _process(_delta: float) -> void:
	if not is_visible_in_tree():
		return
	if last_device != Bindings.using_pad or binding_revision != Bindings.revision:
		refresh_text()
	var bar: VScrollBar = $Text.get_v_scroll_bar()
	$Page.text = ("方向键 ↑ ↓" if last_device else "↑ ↓ / 滚轮") + "  翻阅" if bar.max_value > bar.page + 1 else ""

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var bar: VScrollBar = $Text.get_v_scroll_bar()
	var step := 0
	if event.is_action_pressed("ui_down") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN):
		step = 1
	elif event.is_action_pressed("ui_up") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP):
		step = -1
	if step and bar.max_value > bar.page:
		bar.value += step * maxf(24.0, bar.page - 30.0)
		get_viewport().set_input_as_handled()
