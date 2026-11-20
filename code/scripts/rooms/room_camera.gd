extends Camera2D

## 单个镜头负责整张拼接地图；人物在画面中段自由活动，靠近外缘才卷动。
var room: Node2D
var actor: Node2D
var anchor := Vector2.ZERO
var start_center := Vector2.ZERO
var start_zoom := 1.0
var elapsed := 0.0
var duration := 0.0

func _ready() -> void:
	top_level = true
	process_physics_priority = 50
	process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	make_current()

func frame(next_room: Node2D, next_actor: Node2D, slide_seconds := 0.0) -> void:
	room = next_room
	actor = next_actor
	anchor = actor.global_position
	start_center = global_position
	start_zoom = zoom.x
	elapsed = 0.0
	duration = slide_seconds
	update_view(0.0)

func _physics_process(delta: float) -> void:
	if is_instance_valid(room) and is_instance_valid(actor):
		update_view(delta)

func update_view(delta: float) -> void:
	var rect := Rect2(room.to_global(room.bounds.position), room.bounds.size)
	var screen := get_viewport_rect().size
	var scale_factor := maxf(1.0, maxf(screen.x / rect.size.x, screen.y / rect.size.y))
	var half_view := screen / (2.0 * scale_factor)
	var slack := half_view * Vector2(0.32, 0.28)
	anchor = anchor.clamp(actor.global_position - slack, actor.global_position + slack)
	anchor = anchor.clamp(rect.position + half_view, rect.end - half_view)
	elapsed += delta
	var progress := 1.0 if duration <= 0 else smoothstep(0.0, duration, elapsed)
	global_position = start_center.lerp(anchor, progress)
	zoom = Vector2.ONE * lerpf(start_zoom, scale_factor, progress)
	force_update_scroll()
