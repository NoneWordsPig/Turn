extends Node2D
const LevelMap = preload("res://scripts/rooms/level_map.gd")
@export var map: LevelMap
## 普通共边换房的镜头移动时间（秒）。
@export_range(0.08, 0.6, 0.01) var room_pan_seconds := 0.28
var view: Camera2D
var rooms := []
var residents := {}
var a
var b
var side := 1
var active
var completed := false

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
		actor.get_node("Camera2D").limit_left = -1000000
	for room in rooms:
		room.host = self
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
	add_child(view)
	select_side(1)

func select_side(value: int, walked_across := false) -> void:
	side = value
	for room in rooms:
		room.set_side(side)
	a.visible = true
	a.modulate.a = active.ghost_alpha if side == 2 else 1.0
	b.visible = side == 2
	active = residents[a if side == 1 else b]
	for room in rooms:
		room.get_node("HUD").visible = room == active
	view.frame(active, a if side == 1 else b, room_pan_seconds if walked_across else 0.0)

func special_travel(route) -> void:
	var source = active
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
		source.player.global_position = marker.global_position
		source.player.reset_motion()
		residents[source.player] = destination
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

func track(actor) -> void:
	var old = residents[actor]
	for room in rooms:
		if room.bounds.has_point(room.to_local(actor.global_position)):
			if old != room:
				residents[actor] = room
			return
	# 外边缘封闭；没有下邻房的深坑按本房死亡处理。
	var point: Vector2 = old.to_local(actor.global_position)
	if point.y > minf(old.fall_limit, old.bounds.end.y):
		old.respawn(actor)
	else:
		point.x = clampf(point.x, old.bounds.position.x+12, old.bounds.end.x-12)
		actor.global_position = old.to_global(point)

func _physics_process(delta: float) -> void:
	if not active:
		return
	if Input.is_action_just_pressed("reset_level"):
		get_tree().reload_current_scene()
		return
	if active.busy:
		return
	if Input.is_action_just_pressed("reset"):
		active.reset_local()
		view.frame(active, a if side == 1 else b)
		completed = false
		return
	if completed:
		return
	for actor in [a,b]:
		track(actor)
	var target_side := side
	if not active.get_node("HUD/Reader").visible and Input.is_action_just_pressed("turn"):
		target_side = 3-side
	if target_side != side or residents[a if side == 1 else b] != active:
		select_side(target_side, target_side == side)
	for room in rooms:
		if room != active:
			room.update_devices()
	active._physics_process(delta)
	if active.finished:
		completed = true
		active.status.text = active.title + "  ·  样板关完成！  F4 重新开始"
