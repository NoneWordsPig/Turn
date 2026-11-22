extends Node2D

const LIFETIME := 0.13
const SPACING := 12.0
var marks: Array[Vector2] = []
var ages: Array[float] = []
var frames: Array[Rect2] = []
var scales: Array[Vector2] = []
var sheet: Texture2D
var frame_offset: Vector2

func stamp(body: Sprite2D) -> void:
	var point := body.global_position
	if not marks.is_empty() and marks.back().distance_to(point) < SPACING:
		return
	sheet = body.texture
	frame_offset = body.offset
	var size := sheet.get_size() / Vector2(body.hframes, body.vframes)
	frames.append(Rect2(Vector2(body.frame_coords) * size, size))
	scales.append(body.scale)
	marks.append(point)
	ages.append(0.0)
	queue_redraw()

func clear() -> void:
	marks.clear()
	ages.clear()
	frames.clear()
	scales.clear()
	queue_redraw()

func _physics_process(delta: float) -> void:
	if ages.is_empty():
		return
	for i in ages.size():
		ages[i] += delta
	while not ages.is_empty() and ages[0] >= LIFETIME:
		ages.pop_front()
		marks.pop_front()
		frames.pop_front()
		scales.pop_front()
	queue_redraw()

func _draw() -> void:
	for i in marks.size():
		var strength := 1.0 - ages[i] / LIFETIME
		draw_set_transform(to_local(marks[i]), 0, scales[i])
		draw_texture_rect_region(sheet, Rect2(frame_offset, frames[i].size), frames[i], Color(1, 1, 1, 0.42 * strength))
