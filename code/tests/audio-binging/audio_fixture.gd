@tool
extends AnimatableBody2D

@export_enum("移动墙", "可破坏墙", "易碎地板") var fixture := 0
@export var control_flag: StringName
@export var travel := Vector2(0, -112)
@export var dimensions := Vector2(28, 128)

var origin: Vector2
var moving := false
var hits := 0
var warning := 0.0
var broken_left := 0.0

func _ready() -> void:
	origin = position

func restore() -> void:
	position = origin
	moving = false
	hits = 0
	warning = 0.0
	broken_left = 0.0
	$CollisionShape2D.set_deferred("disabled", false)
	queue_redraw()

func _draw() -> void:
	if hits >= 2 or broken_left > 0.0:
		return
	var body := Rect2(-dimensions * 0.5, dimensions)
	var color := Color("#836454") if fixture == 1 else Color("#48616e")
	if warning > 0.0:
		color = Color("#ce8e51")
	draw_rect(body, color)
	draw_rect(body, Color("#e4b67e"), false, 2)
	if fixture != 0:
		draw_polyline(PackedVector2Array([
			Vector2(-dimensions.x * 0.4, -dimensions.y * 0.4), Vector2(2, -4),
			Vector2(-4, 6), Vector2(dimensions.x * 0.32, dimensions.y * 0.39),
		]), Color("#301f25") if hits or warning > 0.0 else Color("#b29c8d"), 2)

func audio_update(room) -> void:
	match fixture:
		0: slide(room)
		1: absorb_hit(room)
		2:
			check_floor(room)
			room.loop("mechanisms/fragile_floor/warning", self, warning > 0.0)

func slide(room) -> void:
	var target := origin + (travel if room.flag_on(control_flag) else Vector2.ZERO)
	var change := position.move_toward(target, get_physics_process_delta_time() * 92.0) - position
	var can_move := not change.is_zero_approx() and not test_move(global_transform, change)
	if can_move:
		position += change
	if can_move != moving:
		room.sound("mechanisms/moving_wall/move_start" if can_move else "mechanisms/moving_wall/move_stop", self)
	moving = can_move
	room.loop("mechanisms/moving_wall/move_loop", self, moving)

func absorb_hit(room) -> void:
	if hits >= 2:
		return
	for actor in [room.a, room.b]:
		if actor.dash_hit_body != self:
			continue
		hits += 1
		room.sound("mechanisms/breakable_wall/crack" if hits == 1 else "mechanisms/breakable_wall/break", self)
		if hits == 2:
			$CollisionShape2D.set_deferred("disabled", true)
		queue_redraw()
		break

func check_floor(room) -> void:
	var delta := get_physics_process_delta_time()
	if broken_left > 0.0:
		broken_left = maxf(0.0, broken_left - delta)
		if broken_left == 0.0:
			restore()
		return
	if warning > 0.0:
		warning = maxf(0.0, warning - delta)
		if warning == 0.0:
			broken_left = 3.5
			$CollisionShape2D.set_deferred("disabled", true)
			room.sound("mechanisms/fragile_floor/collapse", self)
			queue_redraw()
		return
	for actor in [room.a, room.b]:
		if not room.accepts(self, room.world_of(actor)) or not actor.is_on_floor():
			continue
		var collision := KinematicCollision2D.new()
		if actor.test_move(actor.global_transform, Vector2.DOWN * 3, collision) and collision.get_collider() == self:
			warning = 0.6
			queue_redraw()
			break
