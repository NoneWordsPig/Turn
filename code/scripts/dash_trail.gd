extends Node2D

const LIFETIME := 0.13
const SPACING := 12.0
var marks: Array[Vector2] = []
var ages: Array[float] = []
var outline := PackedVector2Array()
var tint := Color.WHITE

func stamp(body: Polygon2D) -> void:
	var point := body.global_position
	if not marks.is_empty() and marks.back().distance_to(point) < SPACING:
		return
	outline = body.polygon
	tint = body.color
	marks.append(point)
	ages.append(0.0)
	queue_redraw()

func clear() -> void:
	marks.clear()
	ages.clear()
	queue_redraw()

func _physics_process(delta: float) -> void:
	if ages.is_empty():
		return
	for i in ages.size():
		ages[i] += delta
	while not ages.is_empty() and ages[0] >= LIFETIME:
		ages.pop_front()
		marks.pop_front()
	queue_redraw()

func _draw() -> void:
	for i in marks.size():
		var strength := 1.0 - ages[i] / LIFETIME
		draw_set_transform(to_local(marks[i]), 0, Vector2.ONE * lerpf(0.78, 1.0, strength))
		draw_colored_polygon(outline, Color(tint, 0.42 * strength))
