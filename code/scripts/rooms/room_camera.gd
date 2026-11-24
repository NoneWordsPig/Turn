extends "res://scripts/dash_camera.gd"

## 单个镜头负责整张拼接地图；人物在画面中段自由活动，靠近外缘才卷动。
var room: Node2D
var actor: Node2D
var anchor := Vector2.ZERO
var start_center := Vector2.ZERO
var start_zoom := 1.0
var visible_bounds := Rect2()
var start_bounds := Rect2()
var elapsed := 0.0
var duration := 0.0

func _ready() -> void:
	top_level = true
	z_index = 4095 # 房间外的留白盖住世界，HUD 仍显示在上层。
	process_physics_priority = 50
	process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	make_current()

func frame(next_room: Node2D, next_actor: Node2D, slide_seconds := 0.0) -> void:
	room = next_room
	actor = next_actor
	anchor = actor.global_position
	start_center = global_position
	start_zoom = zoom.x
	start_bounds = visible_bounds
	elapsed = 0.0
	duration = slide_seconds
	update_view(0.0)

func _physics_process(delta: float) -> void:
	if is_instance_valid(room) and is_instance_valid(actor):
		update_view(delta)

func update_view(delta: float) -> void:
	var rect := Rect2(room.to_global(room.bounds.position), room.bounds.size)
	var screen := get_viewport_rect().size
	# Scale compact rooms to the available space. Large rooms retain natural scrolling.
	var fit_zoom := maxf(1.0, minf(screen.x / rect.size.x, screen.y / rect.size.y))
	var half_view := screen * (0.5 / fit_zoom)
	var slack := half_view * Vector2(0.32, 0.28)
	anchor = anchor.clamp(actor.global_position - slack, actor.global_position + slack)
	# 比视口小的轴固定在房间中心，大房间仍沿可走方向卷动。
	var travel := (rect.size * 0.5 - half_view).max(Vector2.ZERO)
	anchor = anchor.clamp(rect.get_center() - travel, rect.get_center() + travel)
	elapsed += delta
	var progress := 1.0 if duration <= 0 else smoothstep(0.0, duration, elapsed)
	zoom = Vector2.ONE * lerpf(start_zoom, fit_zoom, progress)
	global_position = start_center.lerp(anchor, progress)
	visible_bounds = Rect2(start_bounds.position.lerp(rect.position, progress), start_bounds.size.lerp(rect.size, progress))
	force_update_scroll()
	queue_redraw()

func _draw() -> void:
	var size := get_viewport_rect().size / zoom
	var center := get_screen_center_position() - global_position
	var screen := Rect2(center - size * 0.5, size)
	var window := Rect2(visible_bounds.position - global_position, visible_bounds.size).intersection(screen)
	var matte := Color("#10181f")
	if not window.has_area():
		draw_rect(screen, matte)
		return
	for band in [
		Rect2(screen.position, Vector2(size.x, window.position.y - screen.position.y)),
		Rect2(Vector2(screen.position.x, window.end.y), Vector2(size.x, screen.end.y - window.end.y)),
		Rect2(Vector2(screen.position.x, window.position.y), Vector2(window.position.x - screen.position.x, window.size.y)),
		Rect2(Vector2(window.end.x, window.position.y), Vector2(screen.end.x - window.end.x, window.size.y)),
	]:
		if band.has_area():
			draw_rect(band, matte)
