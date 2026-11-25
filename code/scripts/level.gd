extends Node2D
const Bindings = preload("res://main_menu/bindings.gd")

@export var level_title := "测试关卡"
## 玩家低于此 Y 坐标时恢复本关初始状态。
@export var fall_limit := 640.0

@onready var a = $Surface/A
@onready var b = $Inner/B
var player
@onready var hud: Label = $HUD/Panel/Status
var inner := false
var channels := {}
var inspecting := false
var notice := ""
var notice_left := 0.0
var leaving := false

func _ready() -> void:
	for world in [$Surface, $Inner]:
		for body in world.find_children("*", "StaticBody2D", true, false):
			body.collision_layer = 2 if world == $Inner else 1
	set_world(false)
	refresh_links()
	update_hud()

func set_world(to_inner: bool) -> void:
	inner = to_inner
	player = b if inner else a
	a.controlled = not inner
	b.controlled = inner
	$Surface.visible = not inner
	$Inner.visible = inner
	player.get_node("Camera2D").make_current()
	player.get_node("Camera2D").reset_smoothing()

func nearest_switch() -> Node2D:
	var nearest: Node2D
	var best := INF
	for lever in get_tree().get_nodes_in_group("switches"):
		if lever.is_visible_in_tree():
			var distance := player.global_position.distance_to(lever.global_position) as float
			if distance <= lever.reach and distance < best:
				nearest = lever
				best = distance
	return nearest

func refresh_links() -> void:
	for group in ["receivers", "switches"]:
		for device in get_tree().get_nodes_in_group(group):
			device.refresh(channels.get(device.channel, false))

func message(value: String) -> void:
	notice = value
	notice_left = 2.0

func _physics_process(delta: float) -> void:
	if leaving:
		return
	var fell := maxf(a.position.y, b.position.y) > fall_limit
	if fell:
		leaving = true
		get_node("/root/RespawnFade").play(get_tree().reload_current_scene)
		return
	if Input.is_action_just_pressed("reset"):
		leaving = true
		get_tree().reload_current_scene()
		return
	if Input.is_action_just_pressed("inspect_state"):
		inspecting = not inspecting
	notice_left -= delta
	if not player.finished:
		if Input.is_action_just_pressed("turn"):
			set_world(not inner)
			notice_left = 0
		if Input.is_action_just_pressed("interact"):
			var lever = nearest_switch()
			if lever:
				var powered: bool = not channels.get(lever.channel, false)
				var direction := 1 if powered else -1
				player.operate_handle(lever.global_position.x - direction * 10, direction, toggle_switch.bind(lever, player, powered))
		for portal in get_tree().get_nodes_in_group("exits"):
			if portal.is_visible_in_tree() and portal.overlaps_body(player):
				if portal.next_level == "":
					a.finished = true
					b.finished = true
				elif get_tree().change_scene_to_file(portal.next_level) == OK:
					leaving = true
					return
				else:
					message("找不到下一关，请检查出口路径。")
	update_hud()

func toggle_switch(lever: Node2D, actor: Node2D, powered: bool) -> void:
	if actor.global_position.distance_to(lever.global_position) > lever.reach:
		return
	# Reject a change that would materialize a solid on the player.
	for device in get_tree().get_nodes_in_group("receivers"):
		if device.channel == lever.channel and device.solid_when_powered == powered:
			var shape = device.get_node("CollisionShape2D")
			var resident = b if $Inner.is_ancestor_of(device) else a
			var body_shape = resident.get_node("CollisionShape2D")
			if shape.shape.collide(shape.global_transform, body_shape.shape, body_shape.global_transform):
				message("机关被玩家挡住。")
				update_hud()
				return
	channels[lever.channel] = powered
	refresh_links()

func update_hud() -> void:
	var lever = nearest_switch()
	var hint := "向右寻找出口"
	if lever:
		hint = "{interact} 拨动开关 %s" % lever.channel
	if notice_left > 0:
		hint = notice
	if player.finished:
		hint = "已完成 · {reset} 再试一次"
	var world_name := "B · Inner / 里世界" if inner else "A · Surface / 表世界"
	hud.text = Bindings.format_hints("%s    |    %s\n%s\n{left} {right} 移动    {jump} 跳跃    {dash} 冲刺    {turn} 换人    {reset} 重置" % [level_title, world_name, hint])
	if inspecting:
		var states := PackedStringArray()
		for device in get_tree().get_nodes_in_group("receivers"):
			states.append("%s[%s] %s" % [device.name, device.channel, "实心" if not device.get_node("CollisionShape2D").disabled else "虚影"])
		hud.text += "\nA %s   B %s    %s" % [Vector2i(a.position), Vector2i(b.position), " · ".join(states)]
