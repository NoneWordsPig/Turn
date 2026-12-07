extends Node2D

var library
var base: String
var room
var hazard
var profile: String
var elapsed := 0.0

func configure(art_library, skin: String, owner_room, kind: String) -> void:
	library = art_library
	base = "scenes/%s/hazards/" % skin
	room = owner_room
	profile = kind
	hazard = get_parent()
	hazard.get_node("Teeth").hide()
	queue_redraw()

func _physics_process(delta: float) -> void:
	elapsed += delta
	queue_redraw()

func tile(path: String, location: Vector2) -> void:
	var texture: Texture2D = library.texture(base + path + "_00.png")
	if texture:
		draw_texture(texture, location)

func _draw() -> void:
	if not room:
		return
	var enabled: bool = not room.flag_on(hazard.disabled_by)
	var bottom: float = hazard.dimensions.y * 0.5
	match profile:
		"electrified_rail":
			tile("electrified_rail/left", Vector2(-32, bottom - 32))
			tile("electrified_rail/right", Vector2(0, bottom - 32))
			if enabled:
				var arc := PackedVector2Array()
				for index in 9:
					arc.append(Vector2(-30 + index * 7.5, -5 + sin(elapsed * 42 + index * 1.9) * 5))
				draw_polyline(arc, Color("#718cf5"), 4)
				draw_polyline(arc, Color("#d1eeff"), 1)
		"laser_hazard":
			var top := -bottom
			tile("laser_emitter_mount/emitter", Vector2(-16, top - 17))
			tile("laser_emitter_mount/receiver", Vector2(-16, bottom - 21))
			if enabled:
				var axis := Vector2(0, top + 6)
				var end := Vector2(0, bottom - 8)
				draw_line(axis, end, Color(1.0, 0.18, 0.32, 0.26), 23)
				draw_line(axis, end, Color("#f54b64"), 7)
				draw_line(axis, end, Color("#ffe5e3"), 2)
		"steam_vent":
			tile("steam_vent/open" if enabled else "steam_vent/closed", Vector2(-16, bottom - 32))
			if enabled:
				for index in 5:
					var rise := fposmod(elapsed * 1.8 + index / 5.0, 1.0)
					var drift := sin(elapsed * 3.6 + index * 2.4) * rise * 15
					draw_circle(Vector2(drift, bottom - 9 - rise * 38), 4 + rise * 10, Color(0.72, 0.84, 0.89, (1 - rise) * 0.36))
