@tool
extends Node2D

@export_enum("光源", "镜子", "棱镜", "接收器") var kind := 0:
	set(value):
		kind = value
		queue_redraw()
@export_enum("右", "下", "左", "上") var direction := 0
@export var slash := true:
	set(value):
		slash = value
		queue_redraw()
@export var beam_range := 900.0
@export var flag: StringName = &"light"
@export var level_wide := false
@export var caption := "旋转镜面"
@export var reach := 48.0
var lit := false
var showing_light := false
var lines := PackedVector2Array()

func can_use() -> bool:
	return kind == 1 or kind == 2

func use(_room) -> void:
	slash = not slash

func _draw() -> void:
	draw_rect(Rect2(-10,-10,20,20), Color.DARK_SLATE_GRAY)
	var color := Color.AQUAMARINE if showing_light or kind == 0 else Color.GOLD
	match kind:
		0: draw_circle(Vector2.ZERO, 7, color)
		1, 2:
			var corner := Vector2(9,-9 if slash else 9)
			draw_line(-corner, corner, color, 3)
			if kind == 2:
				draw_circle(Vector2.ZERO, 4, color)
		3: draw_rect(Rect2(-7,-7,14,14), color, false, 2)
	if not lines.is_empty():
		draw_multiline(lines, Color(0.91,0.85,0.39), 2)

func shine(room) -> void:
	if kind != 0:
		return
	lines.clear()
	var axes := [Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]
	var paths := [[global_position, axes[direction]]]
	var seen := {}
	var side: int = room.world_of(self)
	while not paths.is_empty() and lines.size() < 64:
		var path: Array = paths.pop_back()
		var start: Vector2 = path[0]
		var ray: Vector2 = path[1]
		var end := start + ray * beam_range
		var wall := get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(start, end, side))
		var nearest := beam_range
		if not wall.is_empty():
			end = wall.position
			nearest = start.distance_to(end)
		var hit
		for obj in room.devices:
			if not obj.is_in_group("optics") or obj.kind == 0 or not room.accepts(obj, side):
				continue
			var offset: Vector2 = obj.global_position - start
			var along := offset.dot(ray)
			if along > 2 and along < nearest and absf(offset.cross(ray)) < 10:
				hit = obj
				nearest = along
				end = start + ray * along
		lines.append(to_local(start))
		lines.append(to_local(end))
		if hit == null:
			continue
		var key := str(hit.get_instance_id()) + str(ray)
		if seen.has(key):
			continue
		seen[key] = true
		if hit.kind == 3:
			hit.lit = true
		else:
			var reflected := Vector2(ray.y, ray.x)
			if hit.slash:
				reflected = -reflected
			paths.append([end, reflected])
			if hit.kind == 2:
				paths.append([end, ray])
	queue_redraw()

func sample(room) -> void:
	if kind == 3:
		showing_light = lit
		room.write_flag(flag, lit, level_wide)
		queue_redraw()
		lit = false
