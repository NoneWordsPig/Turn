extends "res://tests/art_binding/device_art.gd"

const EXTRA_TRANSITIONS := {
	"button": {&"down": &"press", &"used": &"release"},
	"sliding_door": {&"open": &"opening", &"closed": &"closing"},
	"bridge": {&"extended": &"deploy", &"retracted": &"retract"},
	"spikes": {&"armed": &"arm", &"safe": &"disarm"},
	"fragile_floor": {&"collapsed": &"collapse"},
	"breakable_wall": {&"broken": &"breaking"},
	"timed_switch": {&"countdown": &"trigger"},
	"tuning_dial": {&"notch_0": &"step", &"notch_1": &"step", &"matched": &"step"},
	"coupled_anchor": {&"strained": &"engage", &"idle": &"settle"},
}

var steady_piece: StringName
var library
var skin: String

func apply_skin(art_library, scene_skin: String, owner_room) -> void:
	library = art_library
	skin = scene_skin
	super.apply_skin(library, skin, owner_room)
	if part == "optic_emitter":
		flip_h = device.direction == 2

func reset_visual() -> void:
	state = _read_state(0.0)
	_play(state)

func _physics_process(delta: float) -> void:
	if not room or not sprite_frames:
		return
	if EXTRA_TRANSITIONS.has(part):
		var next := _read_state(delta)
		if state != next:
			state = next
			_play(EXTRA_TRANSITIONS[part].get(state, state))
	elif part == "record" and state == &"open" and not room.get_node("HUD/Reader").visible:
		state = &"idle"
		play_backwards(&"open")
	super._physics_process(delta)
	if part == "timed_switch" and animation == &"countdown":
		pause()
		set_frame_and_progress(clampi(6 - ceili(device.time_left), 0, 5), 0.0)
	if part == "bridge":
		queue_redraw()

func _read_state(delta: float) -> StringName:
	match part:
		"pressure_plate":
			if device.has_signal("launched"):
				return &"up"
		"button":
			if device.button_press_revision == room.audio_revision and room.flag_on(device.flag):
				return &"down"
		"timed_switch":
			if device.time_left > 0.0:
				return &"countdown"
			return &"expired" if device.timer_started else &"ready"
		"tuning_dial":
			return &"matched" if device.notch == 2 else StringName("notch_%d" % device.notch)
		"coupled_anchor":
			return &"strained" if device.time_left > 0.0 else &"idle"
		"moving_wall":
			return &"moving" if device.moving and steady_piece == &"panel_middle" and position.y < 0.0 else steady_piece
		"breakable_wall":
			return [&"intact", &"cracked", &"broken"][device.hits]
		"fragile_floor":
			if device.broken_left > 0.0:
				return &"collapsed"
			return &"warning" if device.warning > 0.0 else steady_piece
	return super._read_state(delta)

func play_spring_release() -> void:
	if sprite_frames.has_animation(&"release"):
		stop()
		play(&"release")

func draw_part(path: String, position_in_art: Vector2) -> void:
	var texture: Texture2D = library.texture("scenes/%s/%s_00.png" % [skin, path])
	if texture:
		draw_texture(texture, position_in_art)

func _draw() -> void:
	if not library:
		return
	match part:
		"sliding_door":
			draw_doorway()
		"bridge":
			if not device.get_node("CollisionShape2D").disabled:
				draw_deck()
		"spikes":
			draw_part("hazards/spike_strip/base/solo", Vector2(-16, -7))
		_:
			super._draw()

func draw_deck() -> void:
	var sheet := "items/bridge/%s/deck_" % skin
	var width: float = device.get_node("CollisionShape2D").shape.size.x
	var count := roundi(width / 32)
	for segment in count:
		var piece := "left" if segment == 0 else ("right" if segment == count - 1 else "center")
		var texture: Texture2D = library.texture(sheet + piece + "_00.png")
		if texture:
			draw_texture(texture, Vector2(-width * 0.5 + segment * 32, -8))

func draw_doorway() -> void:
	const FRAME := "architecture/doorway/frame/"
	const TRACK := "architecture/doorway/track/"
	draw_part(FRAME + "lintel_middle", Vector2(-16, -96))
	draw_part(FRAME + "lintel_left", Vector2(-48, -96))
	draw_part(FRAME + "lintel_right", Vector2(16, -96))
	for row in 4:
		var texture := "jamb_top" if row == 0 else ("jamb_bottom" if row == 3 else "jamb_middle")
		var y := -64 + row * 32.0
		draw_part(FRAME + texture, Vector2(-48, y))
		draw_set_transform(Vector2(48, y), 0.0, Vector2(-1, 1))
		draw_part(FRAME + texture, Vector2.ZERO)
		draw_set_transform(Vector2.ZERO)
	draw_part(TRACK + "pocket", Vector2(-16, -96))
