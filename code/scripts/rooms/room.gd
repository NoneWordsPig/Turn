@tool
extends Node2D
const Bindings = preload("res://main_menu/bindings.gd")

const LevelMap = preload("res://scripts/rooms/level_map.gd")
const SIDE_WALL_THICKNESS := 16.0
@export var preview_map: LevelMap
## F6 单房试玩时预置此前房间已取得的全层标记。
@export var solo_start_flags: PackedStringArray
## 本地坐标中的房间矩形；在 Level 画布中与相邻 Room 共边。
@export var bounds := Rect2(0, 0, 1024, 576):
	set(value):
		bounds = value
		if Engine.is_editor_hint():
			queue_redraw()
## 按 32 像素一格修改房间宽高。Bounds 保留左上角坐标和精确像素值。
@export_custom(PROPERTY_HINT_NONE, "", PROPERTY_USAGE_EDITOR) var size_in_tiles: Vector2i:
	get:
		return Vector2i((bounds.size / 32).round())
	set(value):
		bounds = Rect2(bounds.position, Vector2(value.maxi(1) * 32))
## 在 Godot 的 2D 画布上标出房间边界。
@export var show_bounds_in_editor := true:
	set(value):
		show_bounds_in_editor = value
		if Engine.is_editor_hint():
			queue_redraw()
var host
var solo_view
var initial_slash := {}
@export var title := "房间"
## 本房没有交互提示时显示。用 {jump} 等动作名引用玩家的当前绑定。
@export_multiline var tutorial_hint := ""
@export_enum("lab", "live", "store") var surface_skin := "lab"
## 自定义重生线的本地 Y 坐标，0 随房间下边界自动计算。
@export var fall_limit := 0.0
@export_range(0.0, 1.0) var ghost_alpha := 0.30
## 关闭后，表侧物件只有显式标为双侧可见时才出现在里侧。
@export var show_surface_in_inner := true

var a
var b
var status: Label
var player
var side := 1
var flags: Dictionary
var local := {}
var run: Dictionary
var busy := false
var finished := false
var inspecting := false
var notice := ""
var notice_time := 0.0
var devices: Array[Node] = []
var optics: Array[Node] = []
var floor_doors: Array[Area2D] = []
var original_colors := {}

func fall_y() -> float:
	return fall_limit if fall_limit != 0 else maxf(600, bounds.end.y + 32)

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	a = $Surface/A
	b = $Inner/B
	status = $HUD/Status
	status.add_theme_stylebox_override("normal", preload("res://interface/sign_panel.tres"))
	status.hide()
	run = get_tree().get_meta("turn_run", {"map": preview_map, "flags": {}, "entry": &"Start"})
	get_tree().set_meta("turn_run", run)
	flags = run.flags
	if not get_parent().has_method("select_side"):
		for key in solo_start_flags:
			flags[StringName(key)] = true
	for world in [$Surface, $Inner]:
		for obj in world.get_children():
			devices.append(obj)
			if obj.is_in_group("floor_doors"):
				floor_doors.append(obj)
			if obj.is_in_group("optics"):
				optics.append(obj)
				initial_slash[obj] = obj.slash
			original_colors[obj] = obj.modulate
			var mask := rule(obj, "solid_in", world_of(obj))
			if obj.is_in_group("room_actors"):
				obj.collision_mask = world_of(obj)
			elif obj is PhysicsBody2D:
				obj.collision_layer = mask
				if obj.is_in_group("crates"):
					obj.collision_mask = world_of(obj)
			elif obj is TileMapLayer and obj.has_node("Rules"):
				obj.tile_set = obj.tile_set.duplicate()
				obj.tile_set.set_physics_layer_collision_layer(0, mask)
	var point = $Entries.get_node_or_null(str(run.entry))
	if not point:
		push_error("入口不存在：" + str(run.entry))
		point = $Entries/Start
	for actor in [a, b]:
		actor.global_position = point.get_node(str(actor.name)).global_position
	if not get_parent().has_method("select_side"):
		build_side_walls([])
		solo_view = preload("res://scripts/rooms/room_camera.gd").new()
		add_child(solo_view)
	set_side(run.get("side", 1))
	if run.get("fade", false):
		busy = true
		freeze(true)
		await fade(1, 0)
		busy = false
		freeze(false)
	run.fade = false

func _draw() -> void:
	if not Engine.is_editor_hint() or not show_bounds_in_editor or not bounds.has_area():
		return
	var color := Color("#ffdb66")
	var top_right := Vector2(bounds.end.x, bounds.position.y)
	var bottom_left := Vector2(bounds.position.x, bounds.end.y)
	draw_dashed_line(bounds.position, top_right, color, 2.0)
	draw_dashed_line(top_right, bounds.end, color, 2.0)
	draw_dashed_line(bounds.end, bottom_left, color, 2.0)
	draw_dashed_line(bottom_left, bounds.position, color, 2.0)
	var caption := "Room  %s × %s" % [bounds.size.x, bounds.size.y]
	draw_string(ThemeDB.fallback_font, bounds.position + Vector2(8, 20), caption,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 16, color)

func build_side_walls(rooms: Array) -> void:
	var walls := StaticBody2D.new()
	walls.name = "SideWalls"
	walls.collision_layer = 3 # 表世界与里世界共用边界。
	walls.collision_mask = 0
	for direction: float in [-1.0, 1.0]:
		var edge_x := bounds.position.x if direction < 0 else bounds.end.x
		var wall_x := edge_x + direction * SIDE_WALL_THICKNESS * 0.5
		var openings: Array[Vector2] = []
		for neighbor in rooms:
			if neighbor == self:
				continue
			var rect := Rect2(to_local(neighbor.to_global(neighbor.bounds.position)), neighbor.bounds.size)
			var neighbor_edge := rect.end.x if direction < 0 else rect.position.x
			if not is_equal_approx(edge_x, neighbor_edge):
				continue
			var top := maxf(bounds.position.y, rect.position.y)
			var bottom := minf(bounds.end.y, rect.end.y)
			if top < bottom:
				openings.append(Vector2(top, bottom))
		openings.sort_custom(func(first: Vector2, second: Vector2) -> bool: return first.x < second.x)
		var wall_top := bounds.position.y
		for opening in openings:
			add_side_wall(walls, wall_x, wall_top, opening.x)
			wall_top = maxf(wall_top, opening.y)
		add_side_wall(walls, wall_x, wall_top, bounds.end.y)
	if walls.get_child_count() > 0:
		add_child(walls)
	else:
		walls.free()

func add_side_wall(walls: StaticBody2D, x: float, top: float, bottom: float) -> void:
	if bottom <= top:
		return
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(SIDE_WALL_THICKNESS, bottom - top)
	var collision := CollisionShape2D.new()
	collision.shape = rectangle
	collision.position = Vector2(x, (top + bottom) * 0.5)
	walls.add_child(collision)

func world_of(obj: Node) -> int:
	return 2 if obj == b or $Inner.is_ancestor_of(obj) else 1

func rule(obj: Node, property: String, fallback: int) -> int:
	var rules := obj.get_node_or_null("Rules")
	return int(rules.get(property)) if rules else fallback

func accepts(obj: Node, which: int) -> bool:
	return bool(rule(obj, "usable_in", world_of(obj)) & which)

func set_side(which: int) -> void:
	if side != which:
		notice_time = 0.0
	side = which
	var backdrop := get_node_or_null("Backdrop") as CanvasItem
	if backdrop:
		backdrop.modulate.a = 1.0 if side == 1 else ghost_alpha
	var inner_backdrop := get_node_or_null("InnerBackdrop") as CanvasItem
	if inner_backdrop:
		inner_backdrop.visible = side == 2
	player = a if side == 1 else b
	a.controlled = side == 1
	b.controlled = side == 2
	$Surface.show()
	$Inner.show()
	for obj in devices:
		var home := world_of(obj)
		var default_visibility := home
		if home == 1 and show_surface_in_inner:
			default_visibility = 3
		obj.visible = bool(rule(obj, "visible_in", default_visibility) & side)
		obj.modulate = original_colors[obj]
		if obj.is_in_group("crates") and obj.collision_layer == 3:
			obj.show_world_skin(surface_skin if side == 1 else "inner")
		if home != side:
			if obj is PhysicsBody2D and (obj.collision_layer & side) != 0:
				obj.z_index = 0
			else:
				obj.modulate.a *= 0.72 if obj == a else ghost_alpha
				obj.z_index = -2
		else:
			obj.z_index = 0
	if solo_view:
		solo_view.frame(self, player)
	# Draw actors on top of floor fixtures.
	player.z_index = 2
	if side == 2:
		b.modulate = Color.WHITE

func freeze(value: bool) -> void:
	for actor in [a, b]:
		actor.finished = value

func flag_on(key: StringName) -> bool:
	return bool(local.get(key, flags.get(key, false)))

## 输入连接以 ! 表示反向，输出标记始终按原名存储。
func input_on(key: StringName) -> bool:
	var text := String(key)
	if text.begins_with("!"):
		return text.length() > 1 and not flag_on(StringName(text.substr(1)))
	return key != &"" and flag_on(key)

func write_flag(key: StringName, value: bool, level_wide: bool) -> void:
	if key == &"":
		return
	if level_wide:
		if value and run.map:
			for recipe in run.map.recipes:
				if recipe.mode != 2 or not recipe.items.has(str(key)):
					continue
				var trial := flags.duplicate()
				var allowed: bool = recipe.allows(trial, key)
				for item in recipe.items:
					if flags.has(item) and not trial.has(item):
						write_room_progress(item, null)
				if recipe.fault_flag and flags.get(recipe.fault_flag) != trial.get(recipe.fault_flag):
					write_room_progress(recipe.fault_flag, trial.get(recipe.fault_flag))
				if not allowed:
					tell("顺序不符")
					return
		write_room_progress(key, value)
	else:
		local[key] = value

# Each room owns its contributions to shared progress. Removing one room's writes
# reveals the most recent surviving value, including an F6 or inherited initial flag.
func write_room_progress(key: StringName, value: Variant) -> void:
	if not run.has("progress_writers"):
		run.progress_writers = {}
	var journal: Dictionary = run.progress_writers
	if not journal.has(key):
		if flags.get(key) == value:
			return
		journal[key] = {0: flags.get(key)}
	var writers: Dictionary = journal[key]
	if flags.get(key) == value and writers.has(get_instance_id()) and writers[get_instance_id()] == value:
		return
	writers.erase(get_instance_id())
	writers[get_instance_id()] = value
	if value == null:
		flags.erase(key)
	else:
		flags[key] = value

func undo_room_progress() -> void:
	var journal: Dictionary = run.get("progress_writers", {})
	for key in journal.keys():
		var writers: Dictionary = journal[key]
		if not writers.erase(get_instance_id()):
			continue
		var value: Variant = writers.values().back()
		if value == null:
			flags.erase(key)
		else:
			flags[key] = value
		if writers.size() == 1:
			journal.erase(key)

func tell(text: String, seconds := 2.0) -> void:
	notice = text
	notice_time = seconds

func nearest():
	var best
	var distance := INF
	for obj in devices:
		if obj.has_method("use") and accepts(obj, side):
			if obj.has_method("can_use") and not obj.can_use():
				continue
			var d: float = obj.global_position.distance_to(player.global_position)
			if d <= obj.reach and d < distance:
				distance = d
				best = obj
	return best

func read_note(heading: String, body: String, pause_player: bool, stamp := "") -> void:
	$HUD/Reader.present(heading + "\n\n" + body, stamp)
	freeze(pause_player)

func fade(from: float, to: float) -> void:
	$HUD/Curtain.color.a = from
	var tween := create_tween()
	tween.tween_property($HUD/Curtain, "color:a", to, 0.16)
	await tween.finished

func travel(exit_id: StringName) -> void:
	var edge = run.map.route_for(scene_file_path, exit_id) if run.map else null
	if not edge:
		tell("出口未连接")
		return
	if edge.required_flag and not input_on(edge.required_flag):
		tell("通路未开启 · " + str(edge.required_flag))
		return
	if host and not edge.next_level:
		host.special_travel(edge)
	else:
		change_room(edge.target_room, edge.entry, edge.transition == 1)

func change_room(path: String, entry: StringName, fading: bool) -> void:
	if busy:
		return
	busy = true
	freeze(true)
	if fading:
		await fade(0, 1)
	run.entry = entry
	run.side = side
	run.fade = fading
	if get_tree().change_scene_to_file(path) != OK:
		$HUD/Curtain.color.a = 0
		busy = false
		freeze(false)
		tell("无法打开目标房间")

func complete() -> void:
	finished = true
	freeze(true)

func restart_current_room() -> void:
	reset_local()

func reset_local(marker := "Entries/Start") -> void:
	undo_room_progress()
	local.clear()
	notice_time = 0
	finished = false
	$HUD/Reader.hide()
	for actor in [a,b]:
		if not host or host.residents[actor] == self:
			actor.finished = false
			actor.global_position = get_node(marker).get_node(str(actor.name)).global_position
			actor.reset_motion()
			if host:
				host.previous_positions[actor] = actor.global_position
	for obj in devices:
		if obj.has_method("restore"):
			obj.restore()
		if obj.is_in_group("detectors"):
			obj.occupied = false
		if obj.is_in_group("plates"):
			obj.pressed = false
		if obj.is_in_group("hazards"):
			obj.elapsed = 0
			obj.position = obj.origin
		if initial_slash.has(obj):
			obj.slash = initial_slash[obj]
			obj.lit = false
			obj.showing_light = false
			obj.lines.clear()
	if side == 2 and run.map and not run.map.permits_turn(flags):
		if host:
			host.select_side(1)
		else:
			set_side(1)

func respawn(actor) -> void:
	var resident = host.residents.get(actor,self) if host else self
	get_node("/root/RespawnFade").play(resident.restore_actor.bind(actor))

func restore_actor(actor) -> void:
	actor.get_node("Sounds").cue("respawn")
	if run.map and run.map.respawn_actor_only:
		actor.global_position = $Respawn.get_node(str(actor.name)).global_position
		actor.reset_motion()
		if host:
			host.previous_positions[actor] = actor.global_position
		for obj in devices:
			if obj.get("reset_on_death") == true:
				if obj.has_method("restore"):
					obj.restore()
				elif obj.get("flag") != null:
					if obj.is_in_group("detectors"):
						obj.occupied = false
					local.erase(obj.flag)
					flags.erase(obj.flag)
	else:
		reset_local("Respawn")
	if host and host.active == self and actor == player:
		host.view.frame(self, player)
	elif solo_view and actor == player:
		solo_view.frame(self, player)
	tell("%s 已在本房间重生" % actor.name)

func cast_beams() -> void:
	for optic in optics:
		if optic.kind in [0, 4]:
			optic.shine(self)

func update_devices() -> void:
	if run.map:
		for recipe in run.map.recipes:
			flags[recipe.output] = recipe.target() > 0 and recipe.count(flags) >= recipe.target()
	if not host:
		cast_beams()
	for obj in devices:
		if obj.has_method("sample"):
			obj.sample(self)
	for obj in devices:
		if obj.has_method("evaluate"):
			obj.evaluate(self)
	for obj in devices:
		if obj.is_in_group("receivers"):
			var powered := input_on(obj.channel)
			if powered == obj.solid_when_powered and obj.get_node("CollisionShape2D").disabled:
				var shape = obj.get_node("CollisionShape2D")
				var query := PhysicsShapeQueryParameters2D.new()
				query.transform = shape.global_transform
				query.shape = shape.shape
				query.collision_mask = 4
				var blocked := false
				for hit in get_world_2d().direct_space_state.intersect_shape(query):
					if obj.collision_layer & world_of(hit.collider):
						blocked = true
				if blocked:
					continue
			obj.refresh(powered)
		elif obj.is_in_group("hazards"):
			var disabled := input_on(obj.disabled_by)
			obj.set_safe(disabled)
			obj.get_node("Teeth").modulate.a = 0.18 if disabled else 1.0
			if disabled:
				continue
			for actor in obj.get_overlapping_bodies():
				if actor.is_in_group("room_actors") and accepts(obj, world_of(actor)) and obj.touches_actor(actor):
					respawn(actor)

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if busy:
		return
	if Input.is_action_just_pressed("reset_level") and run.map:
		flags.clear()
		side = 1
		change_room(run.map.layout if run.map.layout else run.map.first_room, &"Start", false)
		return
	if Input.is_action_just_pressed("reset"):
		restart_current_room()
		return
	if finished:
		status.show()
		status.text = title + "  ·  样板关完成！  " + Bindings.hint("reset_level") + " 重新开始"
		return
	if $HUD/Reader.visible:
		for actor in [a, b]:
			if not host and actor.position.y > fall_y():
				respawn(actor)
		update_devices()
		if Input.is_action_just_pressed("interact"):
			$HUD/Reader.dismiss()
			freeze(false)
		return
	var can_turn: bool = not run.map or run.map.permits_turn(flags, player)
	if not host and can_turn and Input.is_action_just_pressed("turn"):
		set_side(3 - side)
	if Input.is_action_just_pressed("inspect_state"):
		inspecting = not inspecting
	for actor in [a, b]:
		if not host and actor.position.y > fall_y():
			respawn(actor)
	update_devices()
	if get_tree().paused:
		return
	for door in floor_doors:
		if accepts(door, side) and door.overlaps_body(player):
			if door.is_in_group("ending_doors"):
				complete()
				if host:
					host.advance_floor()
				return
			if run.map and run.map.next_floor:
				if host:
					host.advance_floor()
				else:
					change_room(run.map.next_floor, &"Start", false)
				return
			tell("请在本层地图的 Next Floor 选择下一层总图")
	var target = nearest()
	if target and Input.is_action_just_pressed("interact"):
		target.use(self)
		if busy:
			return
	notice_time -= delta
	var hint := tutorial_hint
	if notice_time > 0:
		hint = notice
	elif target:
		hint = "{interact} " + str(target.caption)
	if hint.contains("{"):
		hint = Bindings.format_hints(hint)
	status.visible = inspecting or not hint.is_empty()
	status.text = hint
	if inspecting:
		status.text = "%s   |   %s" % [title, "A · 表世界" if side == 1 else "B · 里世界"]
		if hint:
			status.text += "\n" + hint
		status.text += "\n%s  A%s  B%s\n房间 %s   关卡 %s" % [scene_file_path.get_file(), Vector2i(a.position), Vector2i(b.position), local, flags]
		for obj in devices:
			if obj.is_in_group("receivers"):
				status.text += "\n%s [%s] %s" % [obj.name, obj.channel, "可穿过" if obj.get_node("CollisionShape2D").disabled else "实体"]
