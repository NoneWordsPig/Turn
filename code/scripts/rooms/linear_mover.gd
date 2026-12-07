@tool
extends StaticBody2D
## 头部从放置格沿直线移动。电梯与活塞共用行程、推挤与遇阻检查。
const AXES := [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]
const HEAD := preload("res://assets/art/mechanisms/grid/piston.png")
const DECK := preload("res://assets/art/mechanisms/grid/elevator.png")
@export var channel: StringName
@export var home_contact: StringName
@export var end_contact: StringName
## 抱闸时车体在当前位置停住。中位触点在标线半格内导通。
@export var brake_channel: StringName
@export var index_contact: StringName
@export_range(1, 64) var index_tiles := 3
var braked := false
@export var panel_art: SpriteFrames
var panel: AnimatedSprite2D
@export_enum("右", "下", "左", "上") var direction := 0:
	set(value):
		direction = value
		queue_redraw()
@export_range(1, 64, 1) var travel_tiles := 3:
	set(value):
		travel_tiles = value
		queue_redraw()
@export_range(8, 480, 1, "suffix:px/s") var speed := 96.0
@export var elevator := false
@export var carriage_art: Texture2D
@export var brake_art: Texture2D
var rolling := false
## 自动往返的客梯在两端各停留两秒，可从任一端搭乘。
@export var shuttle := false
var dwell := 2.0
var shuttle_enabled := true
var home: Vector2
var distance := 0.0
var powered := false

func _ready() -> void:
	if panel_art:
		panel = AnimatedSprite2D.new()
		panel.sprite_frames = panel_art
		panel.position = $CollisionShape2D.position
		add_child(panel)
		panel.play("idle")
	home = position
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	process_physics_priority = -20
	set_physics_process(not Engine.is_editor_hint())

func evaluate(room) -> void:
	braked = room.input_on(brake_channel)
	if index_contact:
		room.write_flag(index_contact, absf(distance - index_tiles * 32.0) <= 16.0, false)
	if home_contact:
		room.write_flag(home_contact, is_zero_approx(distance), false)
	if end_contact:
		room.write_flag(end_contact, is_equal_approx(distance, travel_tiles * 32.0), false)
	if panel:
		panel.play("moving" if rolling else "idle")
	if shuttle:
		shuttle_enabled = channel == &"" or room.input_on(channel)
	else:
		powered = room.input_on(channel)

func restore() -> void:
	distance = 0
	braked = false
	position = home
	powered = false
	rolling = false
	dwell = 2.0
	queue_redraw()

func _physics_process(delta: float) -> void:
	if braked:
		if rolling:
			rolling = false
			queue_redraw()
		return
	var goal := float(travel_tiles * 32) if powered else 0.0
	if shuttle and is_equal_approx(distance, goal):
		if rolling:
			rolling = false
			queue_redraw()
		if not powered and not shuttle_enabled:
			return
		dwell -= delta
		if dwell <= 0.0:
			powered = not powered
			dwell = 2.0
		return
	var step := move_toward(distance, goal, speed * delta) - distance
	var previous := distance
	while absf(step) > 0.001:
		var increment := clampf(step, -4.0, 4.0)
		if not advance(AXES[direction] * increment):
			if shuttle:
				powered = not powered
			break
		distance += increment
		step -= increment
		queue_redraw()
	if rolling != (previous != distance):
		rolling = previous != distance
		queue_redraw()

func body_rect(body: PhysicsBody2D) -> Rect2:
	var collider: CollisionShape2D = body.get_node("CollisionShape2D")
	return collider.global_transform * collider.shape.get_rect()

func advance(motion: Vector2) -> bool:
	# 先收集这一小步推到或托住的整组物体，再一起移动，避免把人或箱子挤进墙。
	var candidates := get_tree().get_nodes_in_group("room_actors") + get_tree().get_nodes_in_group("crates")
	var moving: Array[PhysicsBody2D] = [self]
	var following_crate: Array[PhysicsBody2D] = []
	var ids: Array[RID] = [get_rid()]
	var index := 0
	while index < moving.size():
		var rect := body_rect(moving[index])
		var next := Rect2(rect.position + motion, rect.size)
		var top := Rect2(rect.position + Vector2(0.5, -0.6), Vector2(rect.size.x - 1, 0.7))
		for other: PhysicsBody2D in candidates:
			if moving.has(other) or not (other.collision_mask & collision_layer):
				continue
			var other_rect := body_rect(other)
			if next.intersects(other_rect) or top.intersects(other_rect):
				# Horizontal crate motion is already inherited by a grounded rider
				# in move_and_slide. Include it in clearance checks only.
				if (motion.x != 0 and moving[index].is_in_group("crates")
						and top.intersects(other_rect) and other is CharacterBody2D
						and other.is_on_floor() and (other.platform_floor_layers & moving[index].collision_layer)):
					following_crate.append(other)
				moving.append(other)
				ids.append(other.get_rid())
		index += 1
	collision_mask = collision_layer
	var query := PhysicsTestMotionParameters2D.new()
	query.exclude_bodies = ids
	query.motion = motion
	query.margin = 0.01
	for body in moving:
		query.from = body.global_transform
		if PhysicsServer2D.body_test_motion(body.get_rid(), query):
			return false
	for body in moving:
		if not following_crate.has(body):
			body.global_position += motion
	return true

func _draw() -> void:
	var axis: Vector2 = AXES[direction]
	var extent: Vector2 = $CollisionShape2D.shape.size if has_node("CollisionShape2D") else Vector2(32,32)
	var middle := extent * 0.5
	if Engine.is_editor_hint():
		var end := middle + axis * travel_tiles * 32
		draw_dashed_line(middle, end, Color("#e8c48b"), 1, 5)
		draw_circle(end, 3, Color("#e8c48b"))
	elif not elevator and distance > 0:
		draw_line(middle - axis * distance, middle, Color("#435b6c"), 10)
		draw_line(middle - axis * distance, middle, Color("#91a7ac"), 3)
	if panel_art:
		return
	if carriage_art:
		var frame_x := 1 if rolling else 0
		draw_texture_rect_region(carriage_art, Rect2(Vector2.ZERO, extent), Rect2(frame_x * 64, 0, 64, 16))
		if brake_art:
			draw_texture_rect_region(brake_art, Rect2(extent.x - 14, 3, 8, 12), Rect2(frame_x * 16, 0, 16, 24))
	elif elevator:
		draw_texture_rect(DECK, Rect2(Vector2.ZERO, extent), false)
	else:
		draw_set_transform(middle, axis.angle())
		draw_texture_rect(HEAD, Rect2(-extent * 0.5, extent), false)
