extends RefCounted

const TerrainArt = preload("res://tests/art_binding/terrain_art.gd")
const DeviceArt = preload("res://tests/audio-binging/lab_device_art.gd")
const Scenery = preload("res://tests/audio-binging/lab_scenery.gd")
const HazardArt = preload("res://tests/audio-binging/lab_hazard_art.gd")
const PlayerArt = preload("res://tests/audio-binging/lab_player_art.gd")
const Fixture = preload("res://tests/audio-binging/audio_fixture.gd")
const ResonanceControl = preload("res://tests/audio-binging/resonance_control.gd")
const Lift = preload("res://tests/audio-binging/audio_lift.gd")

const OPTICS := ["optic_emitter", "optic_mirror", "optic_prism", "optic_receiver"]
const CONTROLS := ["timed_switch", "tuning_dial", "coupled_anchor"]

var library
var bindings: Array[DeviceArt] = []

func add_world(world: Node2D, skin: String, width: int, windows: PackedFloat32Array, supports: PackedFloat32Array) -> void:
	var scenery := Scenery.new()
	scenery.name = "Scenery"
	world.add_child(scenery)
	scenery.configure(library, skin, width, windows, supports)
	var terrain_art := TerrainArt.new()
	terrain_art.name = "TerrainArt"
	terrain_art.floor_row = 9
	world.add_child(terrain_art)
	terrain_art.apply_skin(library, skin)

func arrange_world(world: Node2D, foreground: bool) -> void:
	world.get_node("Scenery").z_index = -5 if foreground else -7
	world.get_node("TerrainArt").z_index = -1 if foreground else -3

func add_actor(actor, world: String) -> void:
	var frame_key := "actor/" + world
	if not library.frame_sets.has(frame_key):
		library.frame_sets[frame_key] = library.character_frames(world)
	var visual := PlayerArt.new()
	visual.name = "Art"
	visual.position.y = -2.0
	actor.add_child(visual)
	visual.configure(library.frame_sets[frame_key])

func bind(room, device: Node2D, skin: String) -> void:
	if device.is_in_group("stations"):
		bind_station(room, device, skin)
	elif device.is_in_group("plates"):
		part(room, device, skin, "pressure_plate", ["Pad", "Label"], Vector2(0, -9)).scale.x = 1.75
	elif device.is_in_group("crates"):
		part(room, device, skin, "crate", ["Box", "Stripe"], Vector2(0, 2))
	elif device.is_in_group("receivers"):
		bind_receiver(room, device, skin)
	elif device.is_in_group("optics"):
		part(room, device, skin, OPTICS[device.kind])
	elif device.is_in_group("hazards"):
		bind_hazard(room, device, skin)
	elif device is Fixture:
		bind_fixture(room, device, skin)
	elif device is ResonanceControl:
		device.self_modulate.a = 0.0
		part(room, device, skin, CONTROLS[device.kind])
		var label := Label.new()
		label.text = device.caption
		device.add_child(label)
		place_label(room, device, label)
	elif device is Lift:
		bind_lift(room, device, skin)
	elif device.has_node("TopLine"):
		bind_platform(device, skin)
	elif device.is_in_group("collectors"):
		sprite(device, "items/door_lock/%s/locked_00.png" % skin, Vector2(20, 32))

func bind_station(room, device, skin: String) -> void:
	place_label(room, device, device.get_node("Label"))
	match device.kind:
		0:
			var path := "scenes/%s/architecture/" % skin
			for index in 3:
				sprite(device, path + "lift_shafts/rail_00.png", Vector2(0, -63 + index * 32)).show_behind_parent = true
			device.get_node("Mark").hide()
			for layer in ["frame", "cover", "latch"]:
				sprite(device, path + "service_hatches/%s_00.png" % layer, Vector2(0, -1))
		1:
			part(room, device, skin, "lever", ["Mark"])
		2:
			part(room, device, skin, "button" if device.momentary_button else "key", ["Mark"])
		3:
			part(room, device, skin, "record", ["Mark"])
		4:
			device.get_node("Mark").hide()
			sprite(device, "items/record/%s/open_03.png" % skin, Vector2(0, -1))

func place_label(room, device: Node2D, label: Label) -> void:
	const WIDTH := 122.0
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_color_override("font_outline_color", Color("#121921"))
	label.add_theme_constant_override("outline_size", 3)
	label.size = Vector2(WIDTH, 20)
	var x := clampf(device.position.x - WIDTH * 0.5, 8.0, room.bounds.size.x - WIDTH - 8.0)
	label.position = Vector2(x - device.position.x, -46.0)
	label.z_index = 1

func bind_receiver(room, device, skin: String) -> void:
	var kind: String = device.get_meta("audio_part", "sliding_door")
	if kind == "bridge":
		part(room, device, skin, "bridge", ["Plate", "Label"])
	else:
		part(room, device, skin, "sliding_door", ["Plate", "Label"])
		if kind == "door_lock":
			part(room, device, skin, "door_lock", [], Vector2(33, 30), &"", device.channel)

func bind_hazard(room, device, skin: String) -> void:
	var kind: String = device.get_meta("audio_part", "spikes")
	if kind == "spikes":
		part(room, device, skin, kind, ["Teeth"], Vector2(0, -9)).scale.x = 1.375
	else:
		var visual := HazardArt.new()
		device.add_child(visual)
		visual.configure(library, skin, room, kind)

func bind_fixture(room, device, skin: String) -> void:
	device.self_modulate.a = 0.0
	match device.fixture:
		0:
			for row in 4:
				var end_piece := "top" if row == 0 else ("bottom" if row == 3 else "middle")
				part(room, device, skin, "moving_wall", [], Vector2(0, -48 + row * 32), StringName("panel_" + end_piece))
		1:
			for row in 4:
				part(room, device, skin, "breakable_wall", [], Vector2(0, -48 + row * 32))
		2:
			part(room, device, skin, "fragile_floor", [], Vector2(-16, 9), &"tile_left")
			part(room, device, skin, "fragile_floor", [], Vector2(16, 9), &"tile_right")

func bind_lift(room, device, skin: String) -> void:
	if device.style == 0:
		var visual := part(room, device, skin, "pressure_plate", ["Mark"], Vector2(0, -8))
		device.launched.connect(visual.play_spring_release)
	elif not device.rope:
		device.self_modulate.a = 0.0
		for row in 4:
			var end_piece := "top" if row == 0 else ("foot" if row == 3 else "middle")
			sprite(device, "scenes/%s/architecture/ladders/%s_00.png" % [skin, end_piece], Vector2(0, -48 + row * 32))

func bind_platform(device, skin: String) -> void:
	device.get_node("TopLine").hide()
	device.get_node("Brackets").hide()
	for index in 3:
		var piece: String = ["left", "center", "right"][index]
		sprite(device, "scenes/%s/terrain/one_way_platform/%s_00.png" % [skin, piece], Vector2(-32 + index * 32, 8))

func part(room, device: Node2D, skin: String, name: String, placeholders: Array = [], offset := Vector2.ZERO, steady: StringName = &"", flag: StringName = &"") -> DeviceArt:
	var visual := DeviceArt.new()
	visual.part = name
	visual.position = offset
	visual.steady_piece = steady
	visual.state_flag = flag
	for placeholder: String in placeholders:
		visual.placeholders.append(NodePath(placeholder))
	device.add_child(visual)
	visual.apply_skin(library, skin, room)
	bindings.append(visual)
	return visual

func sprite(device: Node2D, path: String, offset: Vector2) -> Sprite2D:
	var visual := Sprite2D.new()
	visual.position = offset
	visual.texture = library.texture(path)
	device.add_child(visual)
	return visual

func reset_visuals() -> void:
	for visual in bindings:
		visual.reset_visual()
