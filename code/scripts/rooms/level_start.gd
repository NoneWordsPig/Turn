extends Node2D
const Bindings = preload("res://main_menu/bindings.gd")
## 共边换房：先更新角色归属，再通知镜头和其他监听者。
signal room_entered(actor: CharacterBody2D, previous: Node2D, destination: Node2D)
signal checkpoint_reached
const LevelMap = preload("res://scripts/rooms/level_map.gd")
@export var map: LevelMap
## 普通共边换房的镜头移动时间（秒）。
@export_range(0.08, 0.6, 0.01) var room_pan_seconds := 0.28
## 控制中的角色跨过接缝后，暂停玩法的总时长（秒）。设为 0 可关闭。
@export_range(0.0, 0.75, 0.01) var room_pause_seconds := 0.34
var view: Camera2D
var rooms := []
var residents := {}
var previous_positions := {}
var a
var b
var side := 1
var active
var completed := false
var room_pause_left := 0.0
var upward_room_pause := false

func _enter_tree() -> void:
	get_tree().set_meta("turn_run", {"map": map, "flags": {}, "entry": &"Start"})

func _ready() -> void:
	for room in get_children():
		if room.has_method("set_side"):
			rooms.append(room)
			if room.scene_file_path == map.first_room:
				active = room
	if rooms.is_empty():
		get_tree().change_scene_to_file.call_deferred(map.first_room)
		return
	if active == null:
		push_error("首房必须是 Level 的一个 Room 实例")
		return
	a = active.a
	b = active.b
	for actor in [a,b]:
		residents[actor] = active
		actor.reparent(self, true)
		actor.process_mode = Node.PROCESS_MODE_PAUSABLE
		previous_positions[actor] = actor.global_position
		actor.get_node("Camera2D").limit_left = -1000000
	for room in rooms:
		room.host = self
		room.process_mode = Node.PROCESS_MODE_PAUSABLE
		room.build_side_walls(rooms)
		for actor in [room.a,room.b]:
			room.devices.erase(actor)
			room.original_colors.erase(actor)
			if actor != a and actor != b:
				actor.get_parent().remove_child(actor)
				actor.free()
		room.a = a
		room.b = b
		room.set_physics_process(false)
	view = preload("res://scripts/rooms/room_camera.gd").new()
	view.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(view)
	process_mode = Node.PROCESS_MODE_ALWAYS
	room_entered.connect(_on_room_entered)
	select_side(1)

func select_side(value: int, walked_across := false) -> void:
	var changed := value != side
	side = value
	for room in rooms:
		room.set_side(side)
	active = residents[a if side == 1 else b]
	a.visible = side == 1 or active.show_surface_in_inner
	a.modulate.a = 0.72 if side == 2 else 1.0
	b.visible = side == 2
	b.modulate = Color.WHITE
	if changed:
		(a if side == 1 else b).get_node("Sounds").cue("outer" if side == 1 else "inner")
	for room in rooms:
		room.get_node("HUD").visible = room == active
	view.frame(active, a if side == 1 else b, room_pan_seconds if walked_across else 0.0)

func special_travel(route) -> void:
	var source = active
	var previous = residents[a]
	for destination in rooms:
		if destination.scene_file_path != route.target_room:
			continue
		var marker = destination.get_node_or_null("Entries/%s/%s" % [route.entry, source.player.name])
		if not marker:
			source.tell("特殊通道入口不存在")
			return
		source.busy = true
		source.freeze(true)
		if route.transition == 1:
			await source.fade(0,1)
		arrive_via_entry(source.player, destination, marker.get_parent())
		select_side(side)
		source.get_node("HUD/Curtain").color.a = 0
		destination.busy = true
		if route.transition == 1:
			await destination.fade(1,0)
		source.busy = false
		destination.busy = false
		source.freeze(false)
		if residents[a] != previous:
			checkpoint_reached.emit()
		return
	source.tell("目标房间未放入当前 Level")

func place_at_entry(actor, destination: Node2D, entry: Node) -> void:
	actor.global_position = entry.get_node(str(actor.name)).global_position
	actor.reset_motion()
	residents[actor] = destination
	previous_positions[actor] = actor.global_position

func arrive_via_entry(actor, destination: Node2D, entry: Node) -> void:
	place_at_entry(actor, destination, entry)

func checkpoint_progress(room: Node2D) -> Dictionary:
	var mirrors := {}
	for other in rooms:
		if other == room:
			continue
		for optic in other.initial_slash:
			if optic.can_use() and optic.slash != other.initial_slash[optic]:
				mirrors[str(get_path_to(optic))] = optic.slash
	return {"flags": room.flags, "mirrors": mirrors}

func restore_checkpoint(checkpoint: Dictionary) -> void:
	var destination: Node2D
	for room in rooms:
		if room.scene_file_path == checkpoint.room:
			destination = room
			break
	if destination == null:
		return
	var flags: Dictionary = checkpoint.get("flags", {})
	for flag in flags:
		if (flag is String or flag is StringName) and flags[flag] is bool:
			destination.flags[StringName(flag)] = flags[flag]
	var mirrors: Dictionary = checkpoint.get("mirrors", {})
	for room in rooms:
		for optic in room.initial_slash:
			var saved: Variant = mirrors.get(str(get_path_to(optic)))
			if optic.can_use() and saved is bool:
				optic.slash = saved
	for actor in [a, b]:
		place_at_entry(actor, destination, destination.get_node("Entries/Start"))
	select_side(1)

func _on_room_entered(actor: CharacterBody2D, previous: Node2D, destination: Node2D) -> void:
	if actor == (a if side == 1 else b):
		select_side(side, true)
		if room_pause_seconds > 0.0:
			var previous_top: float = previous.to_global(previous.bounds.position).y
			var destination_bottom: float = destination.to_global(destination.bounds.end).y
			upward_room_pause = is_equal_approx(previous_top, destination_bottom)
			actor.sample_room_transition_input()
			room_pause_left = room_pause_seconds
			get_tree().paused = true

func end_room_pause() -> void:
	if room_pause_left > 0.0:
		room_pause_left = 0.0
		upward_room_pause = false
		get_tree().paused = false

func _exit_tree() -> void:
	end_room_pause()

func track(actor) -> void:
	var old = residents[actor]
	# 只探测实际运动方向。站在接缝上时保留归属，避免重复触发。
	var motion: Vector2 = actor.global_position - previous_positions[actor]
	previous_positions[actor] = actor.global_position
	var half_size: Vector2 = actor.get_node("CollisionShape2D").shape.size * 0.5
	var current := Rect2(old.to_global(old.bounds.position), old.bounds.size)
	for room in rooms:
		if room == old:
			continue
		var next := Rect2(room.to_global(room.bounds.position), room.bounds.size)
		if minf(current.end.x, next.end.x) <= maxf(current.position.x, next.position.x) and minf(current.end.y, next.end.y) <= maxf(current.position.y, next.position.y):
			continue
		var probe: Vector2 = actor.get_node("CollisionShape2D").global_position
		if (motion.x > 0 and is_equal_approx(current.end.x, next.position.x)) or (motion.x < 0 and is_equal_approx(current.position.x, next.end.x)):
			probe.x += signf(motion.x) * half_size.x
		elif (motion.y > 0 and is_equal_approx(current.end.y, next.position.y)) or (motion.y < 0 and is_equal_approx(current.position.y, next.end.y)):
			probe.y += signf(motion.y) * half_size.y
		else:
			continue
		if next.has_point(probe):
			var previous = residents[a]
			residents[actor] = room
			room_entered.emit(actor, old, room)
			if residents[a] != previous:
				checkpoint_reached.emit()
			return
	# 左右由墙体处理；没有下邻房的深坑按本房死亡处理。
	var point: Vector2 = old.to_local(actor.global_position)
	if old.bounds.grow_individual(half_size.x, half_size.y, half_size.x, half_size.y).has_point(point):
		return
	if point.y > minf(old.fall_y(), old.bounds.end.y):
		old.respawn(actor)

func restart_current_room() -> void:
	end_room_pause()
	active.reset_local()
	view.frame(active, a if side == 1 else b)
	completed = false

func advance_floor() -> void:
	active.change_room(map.next_floor, &"Start", false)

func _physics_process(delta: float) -> void:
	if not active or (get_tree().paused and room_pause_left <= 0.0):
		return
	if Input.is_action_just_pressed("reset_level"):
		get_tree().reload_current_scene()
		return
	if active.busy:
		return
	if Input.is_action_just_pressed("reset"):
		restart_current_room()
		return
	if completed:
		if map.next_floor and Input.is_action_just_pressed("interact"):
			advance_floor()
		return
	if room_pause_left > 0.0:
		var actor = a if side == 1 else b
		var upward_pause_delta := minf(delta, room_pause_left) if upward_room_pause else 0.0
		actor.sample_room_transition_input(upward_pause_delta)
		if room_pause_left > delta:
			room_pause_left -= delta
			return
		end_room_pause()
	for actor in [a,b]:
		track(actor)
		if get_tree().paused:
			return
	var target_side := side
	if not active.get_node("HUD/Reader").visible and Input.is_action_just_pressed("turn") and map.permits_turn(active.flags, active.player):
		target_side = 3-side
	if target_side != side:
		select_side(target_side)
	# 所有光源先传播，再采样接收器。跨房信号不依赖房间在树里的排列顺序。
	for room in rooms:
		room.cast_beams()
	for room in rooms:
		if room != active:
			room.update_devices()
	if get_tree().paused:
		return
	active._physics_process(delta)
	if active.finished:
		completed = true
		active.status.show()
		active.status.text = active.title + "  ·  联调完成"
		if map.next_floor:
			active.status.text += "    " + Bindings.hint("interact") + " 前往下一层"
