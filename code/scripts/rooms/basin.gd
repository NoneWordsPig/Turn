@tool
extends Node2D
## 共用进水信号。池内水位涨满后，里侧热区才安全。
@export var inlet: StringName = &"water"
@export var fire := false:
	set(value):
		fire = value
		queue_redraw()
@export var cells := Vector2i(6, 2):
	set(value):
		cells = value.maxi(1)
		queue_redraw()
@export_range(0.1, 8.0, 0.1) var fill_seconds := 1.2
var fill := 0.0

func restore() -> void:
	fill = 0.0
	queue_redraw()

func sample(room) -> void:
	var next := move_toward(fill, float(room.input_on(inlet)), get_physics_process_delta_time() / fill_seconds)
	if next != fill:
		fill = next
		queue_redraw()
	if not fire or fill >= 1.0:
		return
	var pool := Rect2(Vector2.ZERO, Vector2(cells * 32))
	for actor in [room.a, room.b]:
		if room.accepts(self, room.world_of(actor)):
			var shape: CollisionShape2D = actor.get_node("CollisionShape2D")
			if pool.intersects(global_transform.affine_inverse() * shape.global_transform * shape.shape.get_rect()):
				room.respawn(actor)

func _draw() -> void:
	var size_px := Vector2(cells * 32)
	draw_rect(Rect2(Vector2.ZERO, size_px), Color("#618c99"), false, 2)
	if fire and fill < 1.0:
		draw_rect(Rect2(Vector2.ZERO, size_px), Color("#793729"))
		for x in range(0, int(size_px.x), 16):
			var base := Vector2(x, size_px.y)
			draw_colored_polygon(PackedVector2Array([base, base + Vector2(7,-size_px.y * (1-fill)), base + Vector2(15,0)]), Color.CORAL)
	if fill > 0.0:
		draw_rect(Rect2(Vector2(0,size_px.y*(1-fill)),Vector2(size_px.x, size_px.y*fill)), Color("#418da9cb"))
