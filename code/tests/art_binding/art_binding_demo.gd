extends "res://scripts/rooms/room.gd"

const Library = preload("res://tests/art_binding/art_library.gd")
const Gallery = preload("res://tests/art_binding/art_gallery.gd")
const BINDINGS := {
	&"left": [KEY_A, KEY_LEFT],
	&"right": [KEY_D, KEY_RIGHT],
	&"jump": [KEY_W, KEY_SPACE],
	&"dash": [KEY_J],
	&"turn": [KEY_Q],
	&"interact": [KEY_E],
	&"reset": [KEY_R],
}
const INPUT_HINT := "A/D 或方向键移动    W / Space 跳    J 冲刺    Q 换侧    E 交互    R 重置    V 对齐框"
const PALETTE_META := &"turn_art_palette"

@onready var alignment: Node2D = $Alignment
@onready var gallery: Gallery = $HUD/Gallery
@onready var palette_label: Label = $HUD/Toolbar/Palette
@onready var hint_label: Label = $HUD/Hint
@onready var readout: Label = $HUD/Readout

var art_library := Library.new()
var original_bindings := {}
var palette_index := 0
var show_alignment := false


func _enter_tree() -> void:
	for action: StringName in BINDINGS:
		original_bindings[action] = InputMap.action_get_events(action)
		InputMap.action_erase_events(action)
		for event: InputEvent in original_bindings[action]:
			if not event is InputEventKey:
				InputMap.action_add_event(action, event)
		for key: int in BINDINGS[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)


func _exit_tree() -> void:
	for action: StringName in original_bindings:
		Input.action_release(action)
		InputMap.action_erase_events(action)
		for event: InputEvent in original_bindings[action]:
			InputMap.action_add_event(action, event)


func _ready() -> void:
	super._ready()
	status.hide()
	alignment.draw.connect(_draw_alignment)
	$Surface/A/Art.configure(art_library.character_frames("outer"))
	$Inner/B/Art.configure(art_library.character_frames("inner"))
	_apply_world_skin($Inner, Library.INNER_SKIN)
	palette_index = get_tree().get_meta(PALETTE_META, 0)
	_apply_palette()
	$HUD/Toolbar/Change.pressed.connect(change_palette)
	$HUD/Toolbar/Parts.pressed.connect(_open_gallery)
	gallery.configure(art_library)
	gallery.closed.connect(_close_gallery)
	_refresh_hud()


func change_palette() -> void:
	palette_index = posmod(palette_index + 1, Library.SURFACE_SKINS.size())
	get_tree().set_meta(PALETTE_META, palette_index)
	_apply_palette()
	_refresh_hud()


func _apply_palette() -> void:
	var surface_skin: String = Library.SURFACE_SKINS[palette_index]
	_apply_world_skin($Surface, surface_skin)
	palette_label.text = "%s  ·  %d / %d" % [Library.SKIN_NAMES[surface_skin], palette_index + 1, Library.SURFACE_SKINS.size()]


func _apply_world_skin(world: Node2D, skin: String) -> void:
	world.get_node("TerrainArt").apply_skin(art_library, skin)
	for device in world.get_children():
		var art := device.get_node_or_null("Art")
		if art and art.has_method("apply_skin"):
			art.apply_skin(art_library, skin, self)


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if is_inside_tree():
		_refresh_hud()
		if show_alignment:
			alignment.queue_redraw()


func read_note(heading: String, body: String, pause_player: bool) -> void:
	super.read_note(heading, body, pause_player)
	$HUD/Reader/Text.text = "%s\n\n%s\n\n[E] 收起" % [heading, body]


func _refresh_hud() -> void:
	var target = nearest()
	var interaction := "E  %s" % target.caption if target and not $HUD/Reader.visible else ""
	var world := "表侧" if side == 1 else "里侧"
	hint_label.text = "%s    %s" % [world, INPUT_HINT]
	readout.text = notice if notice_time > 0 else interaction
	if readout.text.is_empty():
		readout.text = "表侧从左到右试拉杆、按钮、钥匙和光学件。里侧可推箱压板。"


func _open_gallery() -> void:
	if $HUD/Reader.visible:
		return
	gallery.show()
	get_tree().paused = true


func _close_gallery() -> void:
	gallery.hide()
	get_tree().paused = false


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_V:
		show_alignment = not show_alignment
		alignment.queue_redraw()


func _draw_alignment() -> void:
	if not show_alignment:
		return
	var actor_shape: CollisionShape2D = player.get_node("CollisionShape2D")
	_draw_shape(actor_shape, Color("#9ce5ff"))
	var foot := alignment.to_local(actor_shape.global_position) + Vector2(0, 18)
	alignment.draw_line(foot - Vector2(16, 0), foot + Vector2(16, 0), Color("#ffe7a0"))
	var world: Node2D = $Surface if side == 1 else $Inner
	for device in world.get_children():
		if device == player:
			continue
		var collision := device.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if collision and not collision.disabled and collision.shape is RectangleShape2D:
			_draw_shape(collision, Color("#ffd077"))


func _draw_shape(collision: CollisionShape2D, color: Color) -> void:
	var rectangle := collision.shape as RectangleShape2D
	var center := alignment.to_local(collision.global_position)
	alignment.draw_rect(Rect2(center - rectangle.size * 0.5, rectangle.size), color, false)
