@tool
extends StaticBody2D

const TileArt = preload("res://scripts/rooms/room_tile_art.gd")
const FLOOR_ART := preload("res://assets/art/mechanisms/grid/floor_tiles.png")
const WALL_ART := preload("res://assets/art/mechanisms/grid/wall_tiles.png")
const FADING_TILE := preload("res://assets/art/mechanisms/grid/fading_platform.png")
const BREAK_FPS := 18.0
const BREAK_FRAMES := 5
const FLOOR_RELEASE_FRAME := 2

enum Kind { RECOVERING_PLATFORM, FRAGILE_FLOOR, FRAGILE_WALL }
enum State { SOLID, COUNTDOWN, BROKEN }

@export_enum("失效平台", "易碎地板", "易碎墙壁") var kind: int = Kind.RECOVERING_PLATFORM:
	set(value):
		kind = value
		if is_node_ready():
			update_shape()
@export_range(0.05, 10, 0.05, "suffix:s") var contact_delay := 0.5
@export_range(0.1, 60, 0.1, "suffix:s") var recovery_delay := 2.0
@export_storage var reset_on_death := true
@export var size_in_tiles := Vector2i.ONE:
	set(value):
		size_in_tiles = value.maxi(1)
		if is_node_ready():
			update_shape()

var state := State.SOLID
var remaining := 0.0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	update_shape()
	set_physics_process(false)

func update_shape() -> void:
	var extent := Vector2(size_in_tiles * 32)
	if kind == Kind.RECOVERING_PLATFORM:
		extent.y -= 20
	$CollisionShape2D.shape.size = extent
	$CollisionShape2D.position = extent * 0.5
	queue_redraw()

func _draw() -> void:
	if not is_node_ready():
		return
	if kind == Kind.RECOVERING_PLATFORM:
		if state != State.BROKEN:
			var rect := Rect2(Vector2.ZERO, $CollisionShape2D.shape.size)
			draw_texture_rect(FADING_TILE, rect, true, Color("#ffcc78") if state == State.COUNTDOWN else Color.WHITE)
		return
	if state == State.BROKEN and remaining <= 0.0:
		return
	var sheet := WALL_ART if kind == Kind.FRAGILE_WALL else FLOOR_ART
	var row := TileArt.theme_row(self)
	for x in size_in_tiles.x:
		var region := TileArt.region(art_column(x), row)
		for y in size_in_tiles.y:
			draw_texture_rect_region(sheet, Rect2(x * 32, y * 32, 32, 32), region)

func art_column(x: int) -> int:
	if state == State.BROKEN:
		var frame := clampi(BREAK_FRAMES - ceili(remaining * BREAK_FPS), 0, BREAK_FRAMES - 1)
		return (1 if kind == Kind.FRAGILE_WALL else 8) + frame
	if state == State.COUNTDOWN:
		# The first two collapse frames still have a supporting top edge.
		if remaining <= FLOOR_RELEASE_FRAME / BREAK_FPS:
			return 8 + clampi(FLOOR_RELEASE_FRAME - ceili(remaining * BREAK_FPS), 0, 1)
		return 4 + clampi(floori((contact_delay - remaining) * 12.0), 0, 3)
	if kind == Kind.FRAGILE_WALL or size_in_tiles.x == 1:
		return 0
	if x == 0:
		return 1
	return 3 if x == size_in_tiles.x - 1 else 2

func actor_contact(normal: Vector2, dash_direction: float) -> void:
	if state != State.SOLID:
		return
	if kind == Kind.FRAGILE_WALL:
		if dash_direction * normal.x < -0.9:
			break_apart()
	elif normal.y < -0.9:
		state = State.COUNTDOWN
		remaining = contact_delay
		set_physics_process(true)
		queue_redraw()

func _physics_process(delta: float) -> void:
	remaining -= delta
	if kind != Kind.RECOVERING_PLATFORM:
		queue_redraw()
	if remaining > 0.00001:
		return
	if state == State.COUNTDOWN:
		break_apart()
	elif kind != Kind.RECOVERING_PLATFORM:
		remaining = 0.0
		set_physics_process(false)
	elif state == State.BROKEN and clear_to_restore():
		restore()

func break_apart() -> void:
	state = State.BROKEN
	$CollisionShape2D.disabled = true
	if kind == Kind.RECOVERING_PLATFORM:
		remaining = recovery_delay
	elif kind == Kind.FRAGILE_FLOOR:
		remaining = (BREAK_FRAMES - FLOOR_RELEASE_FRAME) / BREAK_FPS
	else:
		remaining = BREAK_FRAMES / BREAK_FPS
	set_physics_process(true)
	queue_redraw()

func clear_to_restore() -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = $CollisionShape2D.shape
	query.transform = $CollisionShape2D.global_transform
	query.collision_mask = collision_layer | 4
	for hit in get_world_2d().direct_space_state.intersect_shape(query):
		if hit.collider is CharacterBody2D and hit.collider.collision_mask & collision_layer:
			return false
	return true

func restore() -> void:
	state = State.SOLID
	remaining = 0
	$CollisionShape2D.disabled = false
	set_physics_process(false)
	queue_redraw()
