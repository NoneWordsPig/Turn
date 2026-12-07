extends Node2D

const GRID := 32

var library
var base: String
var room_width: int
var windows: PackedFloat32Array
var braces: PackedFloat32Array

func configure(art_library, skin: String, width: int, window_centers: PackedFloat32Array, brace_positions: PackedFloat32Array) -> void:
	library = art_library
	base = "scenes/%s/" % skin
	room_width = width
	windows = window_centers
	braces = brace_positions
	z_index = -5
	queue_redraw()

func tile(path: String, top_left: Vector2, tint := Color.WHITE) -> void:
	var texture: Texture2D = library.texture(base + path + "_00.png")
	if texture:
		draw_texture(texture, top_left, tint)

func _draw() -> void:
	if not library:
		return
	var subdued := Color(0.66, 0.68, 0.74, 0.42)
	for column in room_width / GRID:
		var x := float(column * GRID)
		var edge := "center"
		if column == 0:
			edge = "left"
		elif x + GRID >= room_width:
			edge = "right"
		tile("terrain/ceiling/" + edge, Vector2(x, 0))
		tile("architecture/bulkheads/panel", Vector2(x, 256), subdued)
	for x in braces:
		tile("architecture/support_beams/cap", Vector2(x - 16, 32), subdued)
		for row in range(64, 288, GRID):
			tile("architecture/support_beams/vertical", Vector2(x - 16, row), subdued)
	for center in windows:
		draw_window(Vector2(center - 64, 128))

func draw_window(top_left: Vector2) -> void:
	var glass := Color(0.73, 0.80, 0.93, 0.82)
	for column in 4:
		var x := float(column * GRID)
		for row in 3:
			tile("architecture/windows/glass", top_left + Vector2(x, row * GRID), glass)
		tile("architecture/windows/edge_horizontal", top_left + Vector2(x, 0))
		draw_set_transform(top_left + Vector2(x, 96), 0, Vector2(1, -1))
		tile("architecture/windows/edge_horizontal", Vector2.ZERO)
		draw_set_transform(Vector2.ZERO)
	for row in 3:
		var y := float(row * GRID)
		tile("architecture/windows/edge_vertical", top_left + Vector2(0, y))
		draw_set_transform(top_left + Vector2(128, y), 0, Vector2(-1, 1))
		tile("architecture/windows/edge_vertical", Vector2.ZERO)
		draw_set_transform(Vector2.ZERO)
