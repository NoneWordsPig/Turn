extends Node2D
## 肉身跨过共边时，两侧的房间归属先更新，再通知监听者。
signal room_entered(actor: CharacterBody2D, previous: Node2D, destination: Node2D)
const LevelMap = preload("res://scripts/rooms/level_map.gd")
@export var map: LevelMap
## 普通共边换房的镜头移动时间（秒）。
@export_range(0.08, 0.6, 0.01) var room_pan_seconds := 0.28
## 肉身跨过接缝后，暂停玩法的总时长（秒）。设为 0 可关闭。
@export_range(0.0, 0.75, 0.01) var room_pause_seconds := 0.34
var view: Camera2D
var rooms := []
var residents := {}
var previous_positions := {}
var a
var b
var spirit_color := Color.WHITE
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
	spirit_color = active.original_colors[b]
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
	side = value
	active = residents[a]
	for room in rooms:
		room.set_side(side)
	a.visible = true
	a.modulate.a = active.ghost_alpha if side == 2 else 1.0
	b.visible = side == 2
	b.modulate = spirit_color
	for room in rooms:
		room.get_node("HUD").visible = room == active
	view.frame(active, a if side == 1 else b, room_pan_seconds if walked_across else 0.0)

func special_travel(route) -> void:
	var source = active
	for destination in rooms:
		if destination.scene_file_path != route.target_room:
			continue
		var marker = destination.get_node_or_null("Entries/%s/A" % route.entry)
		if not marker:
			source.tell("特殊通道入口不存在")
			return
		source.busy = true
		source.freeze(true)
		if route.transition == 1:
			await source.fade(0,1)
		a.global_position = marker.global_position
		previous_positions[a] = a.global_position
		a.reset_motion()
		if source != destination:
			enter_room(destination)
		select_side(side)
		source.get_node("HUD/Curtain").color.a = 0
		destination.busy = true
		if route.transition == 1:
			await destination.fade(1,0)
		source.busy = false
		destination.busy = false
		source.freeze(false)
		return
	source.tell("目标房间未放入当前 Level")

func enter_room(destination: Node2D) -> void:
	residents[a] = destination
	residents[b] = destination
	b.global_position = destination.get_node("Entries/Start/B").global_position
	previous_positions[b] = b.global_position
	b.reset_motion()
	b.awaiting_control = side == 1

func _on_room_entered(_actor: CharacterBody2D, previous: Node2D, destination: Node2D) -> void:
	select_side(side, true)
	if room_pause_seconds > 0.0:
		var previous_top: float = previous.to_global(previous.bounds.position).y
		var destination_bottom: float = destination.to_global(destination.bounds.end).y
		upward_room_pause = side == 1 and is_equal_approx(previous_top, destination_bottom)
		active.player.sample_room_transition_input()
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
	var collider: CollisionShape2D = actor.get_node("CollisionShape2D")
	var half_size: Vector2 = collider.shape.size * 0.5
	if actor == a:
		var next := neighbouring_room(old, collider.global_position, motion, half_size)
		if next:
			enter_room(next)
			room_entered.emit(a, old, next)
			return
	# 左右由墙体处理；没有下邻房的深坑按本房死亡处理。
	var point: Vector2 = old.to_local(collider.global_position)
	# 竖井可供肉身换房，灵跌出当前房间时回到本房重生点。
	if actor == b and motion.y > 0.0 and point.y + half_size.y > old.bounds.end.y:
		old.respawn(b)
		return
	if old.bounds.grow_individual(half_size.x, half_size.y, half_size.x, half_size.y).has_point(point):
		return
	if point.y > minf(old.fall_limit, old.bounds.end.y):
		old.respawn(actor)

func neighbouring_room(old: Node2D, center: Vector2, motion: Vector2, half_size: Vector2) -> Node2D:
	var current := Rect2(old.to_global(old.bounds.position), old.bounds.size)
	for room in rooms:
		if room == old:
			continue
		var next := Rect2(room.to_global(room.bounds.position), room.bounds.size)
		if minf(current.end.x, next.end.x) <= maxf(current.position.x, next.position.x) and minf(current.end.y, next.end.y) <= maxf(current.position.y, next.position.y):
			continue
		var probe := center
		if (motion.x > 0 and is_equal_approx(current.end.x, next.position.x)) or (motion.x < 0 and is_equal_approx(current.position.x, next.end.x)):
			probe.x += signf(motion.x) * half_size.x
		elif (motion.y > 0 and is_equal_approx(current.end.y, next.position.y)) or (motion.y < 0 and is_equal_approx(current.position.y, next.end.y)):
			probe.y += signf(motion.y) * half_size.y
		else:
			continue
		if next.has_point(probe):
			return room
	return null

func _physics_process(delta: float) -> void:
	if not active or (get_tree().paused and room_pause_left <= 0.0):
		return
	if Input.is_action_just_pressed("reset_level"):
		get_tree().reload_current_scene()
		return
	if active.busy:
		return
	if Input.is_action_just_pressed("reset"):
		end_room_pause()
		active.reset_local()
		for actor in [a, b]:
			previous_positions[actor] = actor.global_position
		view.frame(active, a if side == 1 else b)
		completed = false
		return
	if completed:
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
		if room_pause_left > 0.0:
			return
	var target_side := side
	if not active.get_node("HUD/Reader").visible and Input.is_action_just_pressed("turn"):
		target_side = 3-side
	if target_side != side:
		select_side(target_side)
	for room in rooms:
		if room != active:
			room.update_devices()
	active._physics_process(delta)
	if active.finished:
		completed = true
		active.status.text = active.title + "  ·  样板关完成！  F4 重新开始"
