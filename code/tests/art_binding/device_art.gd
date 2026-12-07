extends AnimatedSprite2D
## Translate observed gameplay states to clips. This listener never writes gameplay state.

const TRANSITIONS := {
	"lever": {&"off": &"switch_off", &"on": &"switch_on"},
	"pressure_plate": {&"up": &"release", &"down": &"press"},
	"door_lock": {&"locked": &"relock", &"unlocked": &"unlock"},
	"button": {&"used": &"press"},
	"key": {&"collected": &"collect"},
	"optic_mirror": {&"angle_a": &"rotate_b_to_a", &"angle_b": &"rotate_a_to_b"},
	"optic_prism": {&"angle_a": &"rotate_b_to_a", &"angle_b": &"rotate_a_to_b"},
	"optic_receiver": {&"lit": &"light_up", &"dark": &"dim"},
}
const CRATE_SETTLE_SECONDS := 0.10

@export var part: String
@export var placeholders: Array[NodePath]
@export var state_flag: StringName

var room
var state: StringName
var crate_slide_left := 0.0
var last_crate_x: float
var door_jamb: Texture2D
var door_lintel: Texture2D
@onready var device = get_parent()


func apply_skin(library, skin: String, owner_room) -> void:
	room = owner_room
	sprite_frames = library.part_frames(part, skin)
	var available := not sprite_frames.get_animation_names().is_empty()
	for path in placeholders:
		device.get_node(path).visible = not available
	if device.is_in_group("optics"):
		device.self_modulate.a = 0.0 if available else 1.0
	if part == "sliding_door":
		var frame_path := "scenes/%s/architecture/doorway/frame/" % skin
		door_jamb = library.texture(frame_path + "jamb_middle_00.png")
		door_lintel = library.texture(frame_path + "lintel_middle_00.png")
	if part == "crate":
		last_crate_x = device.position.x
	state = _read_state(0.0)
	_play(state)
	queue_redraw()


func _physics_process(delta: float) -> void:
	if not room or not sprite_frames:
		return
	if part == "optic_emitter":
		queue_redraw()
	var current := _read_state(delta)
	if current != state:
		state = current
		var transitions: Dictionary = TRANSITIONS.get(part, {})
		_play(transitions.get(state, state))
	elif animation != state and not is_playing():
		_play(state)


func _play(clip: StringName) -> void:
	if sprite_frames.has_animation(clip):
		play(clip)


func _read_state(delta: float) -> StringName:
	match part:
		"crate":
			if not is_equal_approx(last_crate_x, device.position.x):
				crate_slide_left = CRATE_SETTLE_SECONDS
			else:
				crate_slide_left = maxf(0.0, crate_slide_left - delta)
			last_crate_x = device.position.x
			return &"sliding" if crate_slide_left > 0.0 else &"idle"
		"pressure_plate":
			return &"down" if device.pressed else &"up"
		"lever":
			return &"on" if room.flag_on(device.flag) else &"off"
		"button":
			return &"used" if room.flag_on(device.flag) else &"up"
		"key":
			return &"collected" if room.flag_on(device.flag) else &"available"
		"door_lock":
			return &"unlocked" if room.flag_on(state_flag) else &"locked"
		"sliding_door":
			return &"open" if device.get_node("CollisionShape2D").disabled else &"closed"
		"bridge":
			return &"retracted" if device.get_node("CollisionShape2D").disabled else &"extended"
		"spikes":
			return &"safe" if room.flag_on(device.disabled_by) else &"armed"
		"record":
			return &"open" if room.get_node("HUD/Reader").visible else &"idle"
		"optic_emitter":
			return &"glow"
		"optic_mirror", "optic_prism":
			return &"angle_a" if device.slash else &"angle_b"
		"optic_receiver":
			return &"lit" if device.showing_light else &"dark"
	return &"idle"


func _draw() -> void:
	if room and part == "optic_emitter" and not device.lines.is_empty():
		draw_multiline(device.lines, Color("#eedd7a"), 2)
	if door_lintel:
		draw_texture(door_lintel, Vector2(-16, -96))
	if door_jamb:
		for row in 4:
			var y := -64 + row * 32.0
			draw_texture(door_jamb, Vector2(-48, y))
			draw_set_transform(Vector2(48, y), 0.0, Vector2(-1, 1))
			draw_texture(door_jamb, Vector2.ZERO)
			draw_set_transform(Vector2.ZERO)
