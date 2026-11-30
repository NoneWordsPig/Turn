extends Node2D
## Distant station wall and relay lamps. All geometry is visual and room-local.
const MONITORS := {
	&"Atrium": preload("res://assets/art/reference/dock.png"),
	&"Counterweight": preload("res://assets/art/reference/observation.png"),
	&"Gallery": preload("res://assets/art/reference/freight.png"),
	&"Terminal": preload("res://assets/art/reference/survey.png"),
}

var refresh_time := 0.0
var phase := 0

func _ready() -> void:
	for room in get_parent().get_children():
		if room.has_method("set_side"):
			var dust := preload("res://interface/pixel_motes.gd").new()
			dust.area = Vector2(room.bounds.size.x * 0.80, room.bounds.size.y * 0.66)
			dust.position = room.position + room.bounds.get_center()
			dust.count = 18
			dust.spread_seed = hash(room.name)
			add_child(dust)

func _process(delta: float) -> void:
	refresh_time += delta
	if refresh_time >= 0.12:
		refresh_time = fmod(refresh_time, 0.12)
		phase += 1
		queue_redraw()

func _draw() -> void:
	var level = get_parent()
	for room in level.rooms:
		var extent: Vector2 = room.bounds.size
		draw_set_transform(room.position + room.bounds.position)
		var inner: bool = level.side == 2
		var panel := Color("#192536") if inner else Color("#172b32")
		var rim := Color("#293449") if inner else Color("#284047")
		var signal_color := Color("#85b9cb") if inner else Color("#a88348")
		draw_rect(Rect2(Vector2.ZERO, extent), Color("#101521") if inner else Color("#0b181e"))
		for x in range(16, int(extent.x) - 110, 128):
			draw_rect(Rect2(x, 32, 112, 126), panel)
			draw_rect(Rect2(x + 3, 35, 106, 2), rim)
			draw_rect(Rect2(x + 8, 49, 96, 62), Color("#0b1820"))
			for slat in 5:
				draw_rect(Rect2(x + 13, 54 + slat * 10, 86, 2), panel)
			draw_rect(Rect2(x + 9, 129, 92, 3), rim)
			draw_rect(Rect2(x + 10 + (phase + x) % 75, 129, 6, 2), signal_color)
		var display: Texture2D = MONITORS.get(room.name)
		if display:
			var screen := Rect2(extent.x * 0.5 - 108, 35, 216, 108)
			draw_rect(screen.grow(4), rim)
			draw_texture_rect_region(display, screen, Rect2(0, 12, 144, 72), Color("#8292ac") if inner else Color("#a6b7bf"))
			draw_rect(Rect2(screen.position + Vector2(0, phase % 108), Vector2(216, 1)), Color(0.72, 0.98, 0.90, 0.08))
		for y in [12, 19, 177]:
			draw_rect(Rect2(0, y, extent.x, 3), rim)
		# The three repeater lamps show locally measured load, seal and optics.
		for i in 3:
			var flag: String = ["weight", "seal", "calibrated"][i]
			var color := Color("#a7dfbd") if room.flag_on(flag) else Color("#484c44")
			draw_rect(Rect2(extent.x - 66 + i * 15, 168, 9, 4), color)
