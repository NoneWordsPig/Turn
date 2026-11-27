@tool
extends Node2D
const MechanismArt = preload("res://scripts/rooms/mechanism_art.gd")
var skin: MechanismArt


@export_enum("激光发射器", "反光镜", "分光棱镜", "激光接收器") var kind := 0:
	set(value):
		kind = value
		notify_property_list_changed()
		queue_redraw()
## 激光发射方向。画布箭头指向出光的一侧。
@export_enum("右", "下", "左", "上") var direction := 0:
	set(value):
		direction = value
		queue_redraw()
## 勾选为正斜线 /，右行光向上反射。取消为反斜线，右行光向下反射。
@export var slash := true:
	set(value):
		slash = value
		queue_redraw()
@export var beam_range := 900.0
@export var flag: StringName = &"light"
@export var level_wide := false
@export var caption := "旋转镜面"
@export var required_flag: StringName
@export var reach := 48.0
var lit := false
var showing_light := false
var lines := PackedVector2Array()

func _validate_property(property: Dictionary) -> void:
	if (property.name in [&"direction", &"beam_range"] and kind != 0
			or property.name == &"slash" and kind not in [1, 2]
			or property.name in [&"flag", &"level_wide"] and kind != 3):
		property.usage &= ~PROPERTY_USAGE_EDITOR

func _ready() -> void:
	if not Engine.is_editor_hint():
		skin = MechanismArt.attach(self, ["optic_emitter", "optic_mirror", "optic_prism", "optic_receiver"][kind])
		if kind == 0:
			skin.rotation = direction * PI / 2
			skin.show_state("glow")

func can_use() -> bool:
	return kind == 1 or kind == 2

func use(room) -> void:
	if required_flag and not room.input_on(required_flag):
		room.tell("校准台待授权 · 请在表侧领取通行印记")
		return
	slash = not slash

func _draw() -> void:
	if skin:
		if not lines.is_empty():
			draw_multiline(lines, Color(0.88, 0.79, 0.28, 0.20), 6)
			draw_multiline(lines, Color(0.98, 0.92, 0.49), 2)
		return
	draw_rect(Rect2(-10,-10,20,20), Color.DARK_SLATE_GRAY)
	var color := Color.AQUAMARINE if showing_light or kind == 0 else Color.GOLD
	match kind:
		0:
			var axis := Vector2.RIGHT.rotated(direction * PI / 2)
			var tip := axis * 21
			draw_circle(Vector2.ZERO, 7, color)
			draw_line(Vector2.ZERO, tip, color, 2)
			draw_colored_polygon(PackedVector2Array([tip, tip - axis * 7 + axis.orthogonal() * 4,
				tip - axis * 7 - axis.orthogonal() * 4]), color)
		1, 2:
			var corner := Vector2(9,-9 if slash else 9)
			draw_line(-corner, corner, color, 3)
			if kind == 2:
				draw_polyline(PackedVector2Array([-corner, Vector2(corner.x, -corner.y), corner]), color, 2)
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
	if kind in [1, 2]:
		skin.show_state("angle_a" if slash else "angle_b", "rotate_b_to_a" if slash else "rotate_a_to_b", "optic_mirror/rotate")
	if kind == 3:
		lit = lit and (not required_flag or room.input_on(required_flag))
		showing_light = lit
		var action := "light_up" if lit else "dim"
		skin.show_state("lit" if lit else "dark", action, "optic_receiver/" + action)
		room.write_flag(flag, lit, level_wide)
		queue_redraw()
		lit = false
