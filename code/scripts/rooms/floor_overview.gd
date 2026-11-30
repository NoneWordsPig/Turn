@tool
extends Node2D
## 楼层总图的编辑辅助线。移动 Room 实例或更改 Bounds 就会刷新。
@export var show_tile_grid := true:
	set(value):
		show_tile_grid = value
		queue_redraw()

const TILE := 32
const OUTLINE := Color("#eac366")
const SEAM := Color("#62d8a8")
const ERROR := Color("#fb7069")
var rectangles: Array[Rect2] = []
var titles: Array[String] = []
var zoom := 1.0

func _ready() -> void:
	set_process(Engine.is_editor_hint())
	if not Engine.is_editor_hint():
		hide()

func _process(_delta: float) -> void:
	var areas: Array[Rect2] = []
	var labels: Array[String] = []
	for room in get_parent().get_children():
		if room.has_method("set_side"):
			areas.append(Rect2(to_local(room.to_global(room.bounds.position)), room.bounds.size))
			labels.append(room.title)
	var scale_x := maxf(get_canvas_transform().get_scale().x, 0.05)
	if rectangles != areas or titles != labels or not is_equal_approx(zoom, scale_x):
		rectangles = areas
		titles = labels
		zoom = scale_x
		queue_redraw()

func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	for i in rectangles.size():
		var r := rectangles[i]
		if not r.has_area():
			continue
		if show_tile_grid and TILE * zoom >= 8.0:
			var grid := Color(0.78, 0.83, 0.86, 0.16)
			for x in range(TILE, ceili(r.size.x), TILE):
				draw_line(r.position + Vector2(x, 0), Vector2(r.position.x + x, r.end.y), grid)
			for y in range(TILE, ceili(r.size.y), TILE):
				draw_line(r.position + Vector2(0, y), Vector2(r.end.x, r.position.y + y), grid)
		draw_rect(r, OUTLINE, false, 2 / zoom)
		var text_size := clampi(roundi(15 / zoom), 10, 64)
		draw_string(ThemeDB.fallback_font, r.position + Vector2(8, text_size * 2.5),
			titles[i], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 16, text_size, OUTLINE)
	for i in rectangles.size():
		for j in range(i + 1, rectangles.size()):
			draw_contact(rectangles[i], rectangles[j])

func draw_contact(a: Rect2, b: Rect2) -> void:
	if a.intersects(b):
		var overlap := a.intersection(b)
		draw_rect(overlap, Color(ERROR, 0.32))
		draw_rect(overlap, ERROR, false, 3 / zoom)
		return
	var start := a.position.max(b.position)
	var end := a.end.min(b.end)
	if (is_equal_approx(start.x, end.x) and start.y < end.y
			or is_equal_approx(start.y, end.y) and start.x < end.x):
		draw_line(start, end, SEAM, 4 / zoom)
