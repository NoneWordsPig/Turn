@tool
extends Node2D
const MechanismArt = preload("res://scripts/rooms/mechanism_art.gd")
var skin: MechanismArt


@export_enum("激光发射器", "反光镜", "分光棱镜", "激光接收器", "邻房入光口（单房预览）") var kind := 0:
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
## 表侧发射器在同一位置向里侧投光，两束光分别与各自世界碰撞。
@export var project_to_inner := true
## 光束可穿过共边的开口进入相邻房间，墙和遮光箱依然挡光。
@export var cross_room := false
## 此接收器由邻房供光。F6 单独运行时模拟该输入。
@export var neighbor_feed := false
## 固定镜作为光路的路标。带金色铰链的镜面可以用交互键旋转。
@export var adjustable := true
@export var flag: StringName = &"light"
@export var level_wide := false
@export var caption := "旋转镜面"
@export var required_flag: StringName
@export var locked_message := "校准台待授权 · 请在表侧领取通行印记"
@export var reach := 48.0
var lit := false
var showing_light := false
var lines := PackedVector2Array()

func _validate_property(property: Dictionary) -> void:
	if (property.name in [&"direction", &"beam_range", &"project_to_inner", &"cross_room"] and kind not in [0, 4]
			or property.name == &"neighbor_feed" and kind != 3
			or property.name == &"slash" and kind not in [1, 2]
			or property.name == &"adjustable" and kind not in [1, 2]
			or property.name in [&"flag", &"level_wide"] and kind != 3):
		property.usage &= ~PROPERTY_USAGE_EDITOR

func _ready() -> void:
	if not Engine.is_editor_hint() and kind != 4:
		skin = MechanismArt.attach(self, ["optic_emitter", "optic_mirror", "optic_prism", "optic_receiver"][kind])
		if kind == 0:
			skin.rotation = direction * PI / 2
			skin.show_state("glow")

func can_use() -> bool:
	return adjustable and kind in [1, 2]

func use(room) -> void:
	if not can_use():
		return
	if required_flag and not room.input_on(required_flag):
		room.tell(locked_message)
		return
	slash = not slash

func _draw() -> void:
	if kind in [1, 2]:
		draw_circle(Vector2(10, -10), 3.5, Color.GOLD if adjustable else Color.SLATE_GRAY)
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
		4:
			var axis := Vector2.RIGHT.rotated(direction * PI / 2)
			var normal := axis.orthogonal()
			draw_line(normal * 8, normal * -8, Color.LIGHT_SKY_BLUE, 2)
			draw_polyline(PackedVector2Array([normal * 5, axis * 7, -normal * 5]), Color.LIGHT_SKY_BLUE, 2)
	if not lines.is_empty():
		draw_multiline(lines, Color(0.91,0.85,0.39), 2)

func shine(room) -> void:
	if kind != 0 and (kind != 4 or room.host):
		return
	lines.clear()
	var home: int = room.world_of(self)
	trace(room, home, room.side == home or not project_to_inner)
	if home == 1 and project_to_inner:
		trace(room, 2, room.side == 2)
	queue_redraw()

func trace(room, side: int, draw_beam: bool) -> void:
	var axes := [Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]
	var paths := [[global_position, axes[direction], room, beam_range]]
	var seen := {}
	while not paths.is_empty():
		var path: Array = paths.pop_back()
		var start: Vector2 = path[0]
		var ray: Vector2 = path[1]
		var chamber = path[2]
		var remaining: float = path[3]
		var rect := Rect2(chamber.to_global(chamber.bounds.position), chamber.bounds.size)
		var edge := rect.end.x-start.x if ray.x > 0 else start.x-rect.position.x
		if ray.y != 0:
			edge = rect.end.y-start.y if ray.y > 0 else start.y-rect.position.y
		var nearest := clampf(edge, 0, remaining)
		var end := start + ray * nearest
		var wall := get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(start, end, side))
		if not wall.is_empty():
			end = wall.position
			nearest = start.distance_to(end)
		var hit
		for obj in chamber.optics:
			if obj.kind in [0, 4] or not chamber.accepts(obj, side):
				continue
			var offset: Vector2 = obj.global_position - start
			var along := offset.dot(ray)
			if along > 2 and along < nearest and absf(offset.cross(ray)) < 10:
				hit = obj
				nearest = along
				end = start + ray * along
		if draw_beam:
			lines.append(to_local(start))
			lines.append(to_local(end))
		if hit == null:
			if cross_room and chamber.host and wall.is_empty() and edge >= 0 and edge + 1 < remaining:
				var across := end + ray * 0.5
				for neighbor in chamber.host.rooms:
					if neighbor != chamber and neighbor.bounds.has_point(neighbor.to_local(across)):
						paths.append([across, ray, neighbor, remaining-edge-0.5])
						break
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
			paths.append([end, reflected, chamber, beam_range])
			if hit.kind == 2:
				paths.append([end, ray, chamber, beam_range])

func sample(room) -> void:
	if kind in [1, 2]:
		skin.show_state("angle_a" if slash else "angle_b", "rotate_b_to_a" if slash else "rotate_a_to_b", "optic_mirror/rotate")
	if kind == 3:
		if neighbor_feed and not room.host:
			lit = true
		lit = lit and (not required_flag or room.input_on(required_flag))
		showing_light = lit
		var action := "light_up" if lit else "dim"
		skin.show_state("lit" if lit else "dark", action, "optic_receiver/" + action)
		room.write_flag(flag, lit, level_wide)
		queue_redraw()
		lit = false
