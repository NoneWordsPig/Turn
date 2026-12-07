@tool
extends "res://scripts/rooms/room.gd"

const AudioBank = preload("res://tests/audio-binging/audio_bank.gd")
const ArtLibrary = preload("res://tests/art_binding/art_library.gd")
const RoomArt = preload("res://tests/audio-binging/lab_room_art.gd")
const HAZARDS := {
	"spikes": ["arm", "disarm", "movement_loop"],
	"electrified_rail": ["power_on", "power_off", "active_loop"],
	"steam_vent": ["start", "stop", "active_loop"],
	"laser_hazard": ["activate", "deactivate", "active_loop"],
}

@export var initial_flags: Array[StringName]
@export_enum("scene_live", "scene_lab", "scene_store") var surface_skin := "scene_lab"
@export var window_centers := PackedFloat32Array()
@export var beam_centers := PackedFloat32Array()

var audio
var audio_revision := 0
var reading_source: Node2D
var states := {}
var watchers: Array[Node] = []
var room_art := RoomArt.new()
var surface_background: Color
var sync_art := true

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	if get_parent().has_method("select_side"):
		audio = get_parent().get_node("Audio")
		room_art.library = get_parent().art_library
	else:
		audio = AudioBank.new()
		add_child(audio)
		room_art.library = ArtLibrary.new()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	surface_background = $Backdrop.color
	room_art.add_world($Surface, surface_skin, int(bounds.size.x), window_centers, beam_centers)
	room_art.add_world($Inner, ArtLibrary.INNER_SKIN, int(bounds.size.x), window_centers, beam_centers)
	super._ready()
	for flag in initial_flags:
		local[flag] = true
	original_colors[b] = Color.WHITE
	for device in devices:
		room_art.bind(self, device, surface_skin if world_of(device) == 1 else ArtLibrary.INNER_SKIN)
		if device.has_method("audio_update") or device.is_in_group("plates") or device.is_in_group("receivers") or device.is_in_group("optics") or device.is_in_group("hazards"):
			watchers.append(device)
	if not get_parent().has_method("select_side"):
		for actor in [a, b]:
			actor.action_sound.connect(_solo_action_sound.bind(actor))

func _solo_action_sound(event_id: String, gain_db: float, actor: Node2D) -> void:
	if actor == player:
		audio.play(event_id, actor, event_id.begins_with("character/dashing/"), gain_db)

func is_foreground(source: Node2D) -> bool:
	return (not host or host.active == self) and world_of(source) == side

func sound(event_id: String, source: Node2D, replace_transition := false) -> void:
	if is_foreground(source):
		audio.play(event_id, source, replace_transition)

func loop(event_id: String, source: Node2D, enabled: bool) -> void:
	audio.set_loop(event_id, source, enabled and is_foreground(source))

func edge(source: Node2D, current: bool, on: String, off: String) -> void:
	var previous: bool = states.get(source, current)
	states[source] = current
	if current != previous:
		sound(on if current else off, source, true)

func set_side(which: int) -> void:
	var prior := side
	super.set_side(which)
	room_art.arrange_world($Surface, which == 1)
	room_art.arrange_world($Inner, which == 2)
	$Backdrop.color = surface_background if which == 1 else Color("#211a2d")
	if solo_view and which != prior:
		audio.clear_loops()
		audio.play("character/control_handoff/to_inner" if which == 2 else "character/control_handoff/to_outer")

func update_devices() -> void:
	super.update_devices()
	for device in watchers:
		if device.has_method("audio_update"):
			device.audio_update(self)
		if device.is_in_group("plates"):
			edge(device, device.pressed, "mechanisms/pressure_plate/press", "mechanisms/pressure_plate/release")
		elif device.is_in_group("receivers"):
			var passable: bool = device.get_node("CollisionShape2D").disabled
			match str(device.get_meta("audio_part", "sliding_door")):
				"bridge":
					edge(device, not passable, "mechanisms/bridge/deploy", "mechanisms/bridge/retract")
				"door_lock":
					edge(device, passable, "mechanisms/door_lock/unlock", "mechanisms/door_lock/relock")
				_:
					edge(device, passable, "mechanisms/sliding_door/opening", "mechanisms/sliding_door/closing")
		elif device.is_in_group("optics"):
			if device.kind == 0:
				loop("mechanisms/optic_emitter/active_loop", device, true)
			elif device.kind == 3:
				edge(device, device.showing_light, "mechanisms/optic_receiver/light_up", "mechanisms/optic_receiver/dim")
		elif device.is_in_group("hazards"):
			var profile: String = device.get_meta("audio_part", "spikes")
			var prefix := "mechanisms/" + profile + "/"
			var enabled := not flag_on(device.disabled_by)
			var labels: Array = HAZARDS[profile]
			edge(device, enabled, prefix + labels[0], prefix + labels[1])
			var moving: bool = profile != "spikes" or device.travel != Vector2.ZERO
			loop(prefix + labels[2], device, moving and enabled)
	if sync_art:
		room_art.reset_visuals()
		sync_art = false

func write_flag(key: StringName, value: bool, level_wide: bool) -> void:
	super.write_flag(key, value, level_wide)
	if level_wide and value and run.map:
		for recipe in run.map.recipes:
			if recipe.items.has(str(key)) and recipe.count(flags) >= recipe.target() and not flag_on(recipe.output):
				if not host or host.active == self:
					audio.play("mechanisms/collector/complete")

func reset_local(marker := "Entries/Start") -> void:
	super.reset_local(marker)
	for flag in initial_flags:
		local[flag] = true
	states.clear()
	reading_source = null
	sync_art = true
	audio_revision += 1
	audio.stop_all()

func respawn(actor) -> void:
	var audible: bool = actor == player and (not host or host.active == self)
	if audible:
		for device in watchers:
			if device.is_in_group("hazards") and str(device.get_meta("audio_part", "spikes")) == "spikes" and not flag_on(device.disabled_by) and accepts(device, world_of(actor)) and device.overlaps_body(actor):
				sound("mechanisms/spikes/hit", device)
				break
	super.respawn(actor)
	if audible:
		var revision := audio_revision
		await get_tree().create_timer(0.15, false, true).timeout
		if revision == audio_revision and is_instance_valid(actor) and actor == player and (not host or host.active == self):
			audio.play("character/respawn/return", actor)

func travel(exit_id: StringName) -> void:
	var route = run.map.route_for(scene_file_path, exit_id) if run.map else null
	var valid: bool = side == 1 and route != null and (not route.required_flag or flag_on(route.required_flag))
	if not host or host.active == self:
		audio.play("mechanisms/portal/enter" if valid else "mechanisms/portal/blocked")
	super.travel(exit_id)

func read_note(heading: String, body: String, pause_player: bool, stamp := "") -> void:
	reading_source = nearest()
	super.read_note(heading, body, pause_player, stamp)
	audio.play("mechanisms/record/open", reading_source, true)

func complete() -> void:
	super.complete()
	audio.clear_loops()
	audio.play("mechanisms/goal/complete")

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var read: bool = $HUD/Reader.visible
	if not host and (Input.is_action_just_pressed("reset") or Input.is_action_just_pressed("reset_level")):
		audio.stop_all()
	super._physics_process(delta)
	if read and not $HUD/Reader.visible:
		audio.play("mechanisms/record/close", reading_source, true)
		reading_source = null
