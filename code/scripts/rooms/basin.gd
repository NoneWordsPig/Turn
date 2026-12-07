@tool
extends Node2D
## 共用进水信号。池内水位涨满后，里侧热区才安全。
const TANK = preload("res://assets/art/mechanisms/basin/tank.tres")
const FURNACE = preload("res://assets/art/mechanisms/basin/furnace.tres")
const FLAME = preload("res://assets/art/mechanisms/basin/flame.png")
const WATER = preload("res://assets/art/mechanisms/basin/water.png")
const STEAM = preload("res://assets/art/mechanisms/basin/steam.png")
const FRAME_COUNT := 8
const TILE_WIDTH := 64
const FLAME_FPS := 12
const WATER_FPS := 8
const WATER_SURFACE_HEIGHT := 12
const WATER_DEPTH_HEIGHT := 32
const STEAM_HEIGHT := 32

@export var inlet: StringName = &"water"
## 可供取样按钮读取的满水触点。
@export var full_flag: StringName
@export var fire := false:
	set(value):
		fire = value
		update_art_mode()
@export var cells := Vector2i(6, 2):
	set(value):
		cells = value.maxi(1)
		queue_redraw()
@export_range(0.1, 8.0, 0.1) var fill_seconds := 1.2
@export var animated_art := false:
	set(value):
		animated_art = value
		update_art_mode()
var fill := 0.0
var animation_time := 0.0
var flame_frame := 0
var water_frame := 0

func _ready() -> void:
	update_art_mode()

func update_art_mode() -> void:
	texture_filter = TEXTURE_FILTER_NEAREST if animated_art or fire else TEXTURE_FILTER_PARENT_NODE
	set_process((animated_art or fire) and not Engine.is_editor_hint())
	queue_redraw()

func _process(delta: float) -> void:
	var hot_effect := fire and fill < 1.0 and (animated_art or fill > 0.0)
	var water_effect := animated_art and fill > 0.0
	if not is_visible_in_tree() or not (hot_effect or water_effect):
		return
	animation_time += delta
	var next_flame := int(animation_time * FLAME_FPS) % FRAME_COUNT
	var next_water := int(animation_time * WATER_FPS) % FRAME_COUNT
	if (hot_effect and next_flame != flame_frame) or (water_effect and next_water != water_frame):
		queue_redraw()
	flame_frame = next_flame
	water_frame = next_water

func restore() -> void:
	fill = 0.0
	queue_redraw()

func sample(room) -> void:
	var next := move_toward(fill, float(room.input_on(inlet)), get_physics_process_delta_time() / fill_seconds)
	if next != fill:
		fill = next
		queue_redraw()
	if full_flag:
		room.write_flag(full_flag, fill >= 1.0, false)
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
	if animated_art:
		draw_animated_basin(size_px)
		return
	draw_rect(Rect2(Vector2.ZERO, size_px), Color("#618c99"), false, 2)
	var fire_alpha := flame_opacity()
	if fire and fire_alpha > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size_px), Color(Color("#793729"), fire_alpha))
		for x in range(0, int(size_px.x), 16):
			var base := Vector2(x, size_px.y)
			draw_colored_polygon(PackedVector2Array([base, base + Vector2(7, -size_px.y), base + Vector2(15, 0)]), Color(Color.CORAL, fire_alpha))
	var waterline := size_px.y * (1.0 - fill)
	if fill > 0.0:
		draw_rect(Rect2(Vector2(0, waterline), Vector2(size_px.x, size_px.y - waterline)), Color("#418da9cb"))
	if fire and fill > 0.0 and fill < 1.0:
		draw_steam(0.0, size_px.x, waterline)

func flame_opacity() -> float:
	return 1.0 - smoothstep(0.04, 0.48, fill)

func draw_animated_basin(size_px: Vector2) -> void:
	draw_style_box(FURNACE if fire else TANK, Rect2(Vector2.ZERO, size_px))
	var chamber := Rect2(Vector2(4, 4), size_px - Vector2(8, 8))
	var water_height := floorf(chamber.size.y * fill)
	var waterline := chamber.end.y - water_height
	var fire_alpha := flame_opacity()
	if fire and fire_alpha > 0.0:
		# 水面盖过池底的火根，火焰的绘制区域始终固定。
		for x in range(0, int(chamber.size.x), TILE_WIDTH):
			var frame := (flame_frame + 3 * floori(float(x) / TILE_WIDTH)) % FRAME_COUNT
			var width := minf(TILE_WIDTH, chamber.size.x - x)
			var destination := Rect2(chamber.position + Vector2(x, 0), Vector2(width, chamber.size.y))
			draw_texture_rect_region(FLAME, destination, Rect2(frame * TILE_WIDTH, 0, width, TILE_WIDTH), Color(1, 1, 1, fire_alpha))
	if water_height > 0:
		draw_water(Rect2(chamber.position.x, waterline, chamber.size.x, water_height))
	if fire and fill > 0.0 and fill < 1.0:
		draw_steam(chamber.position.x, chamber.size.x, waterline)

func draw_water(area: Rect2) -> void:
	var surface_height := minf(WATER_SURFACE_HEIGHT, area.size.y)
	var frame_x := water_frame * TILE_WIDTH
	for x in range(0, int(area.size.x), TILE_WIDTH):
		var width := minf(TILE_WIDTH, area.size.x - x)
		var surface := Rect2(area.position + Vector2(x, 0), Vector2(width, surface_height))
		draw_texture_rect_region(WATER, surface, Rect2(frame_x, 0, width, WATER_SURFACE_HEIGHT))
		for y in range(int(surface_height), int(area.size.y), WATER_DEPTH_HEIGHT):
			var height := minf(WATER_DEPTH_HEIGHT, area.size.y - y)
			var depth := Rect2(area.position + Vector2(x, y), Vector2(width, height))
			draw_texture_rect_region(WATER, depth, Rect2(frame_x, WATER_SURFACE_HEIGHT, width, height))

func draw_steam(left: float, width_px: float, waterline: float) -> void:
	var opacity := smoothstep(0.0, 0.22, fill) * (1.0 - smoothstep(0.66, 1.0, fill))
	for x in range(0, int(width_px), TILE_WIDTH):
		var frame := (flame_frame + 5 * floori(float(x) / TILE_WIDTH)) % FRAME_COUNT
		var width := minf(TILE_WIDTH, width_px - x)
		var destination := Rect2(left + x, waterline - STEAM_HEIGHT + 4.0, width, STEAM_HEIGHT)
		draw_texture_rect_region(STEAM, destination, Rect2(frame * TILE_WIDTH, 0, width, STEAM_HEIGHT), Color(1, 1, 1, opacity))
