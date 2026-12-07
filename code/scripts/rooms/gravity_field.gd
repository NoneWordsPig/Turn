@tool
extends Area2D
## 通电后降低本区域内同侧角色的重力，离开或断电时立即恢复。
const CORNER := preload("res://assets/art/mechanisms/gravity_field_inner.png")
const PARTICLE := preload("res://assets/art/mechanisms/gravity_particle_inner.png")
const CORNER_SIZE := Vector2(16, 16)
const PARTICLE_PITCH := 48

@export var channel: StringName
@export var size_in_tiles := Vector2i(5, 7)
@export_range(0.1, 1.0, 0.05) var gravity_scale := 0.3
var occupants: Array[CharacterBody2D] = []
var powered := false
var rise := 0.0
@onready var field_art: Node2D = $FieldArt

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var extent := Vector2(size_in_tiles) * 32
	$CollisionShape2D.shape.size = extent
	$CollisionShape2D.position = extent * 0.5
	field_art.draw.connect(draw_field)
	set_process(false)

func sample(room) -> void:
	var on: bool = room.input_on(channel)
	if on != powered:
		powered = on
		set_process(powered)
		field_art.queue_redraw()
	for actor in [room.a, room.b]:
		var affected: bool = powered and room.accepts(self, room.world_of(actor)) and overlaps_body(actor)
		if affected and not occupants.has(actor):
			occupants.append(actor)
			actor.gravity_fields[self] = gravity_scale
		elif not affected and occupants.has(actor):
			occupants.erase(actor)
			actor.gravity_fields.erase(self)

func restore() -> void:
	for actor in occupants:
		if is_instance_valid(actor):
			actor.gravity_fields.erase(self)
	occupants.clear()
	powered = false
	rise = 0.0
	set_process(false)
	field_art.queue_redraw()

func _exit_tree() -> void:
	restore()

func _process(delta: float) -> void:
	var previous_pixel := floori(rise)
	rise = fposmod(rise + delta * 20.0, PARTICLE_PITCH)
	if floori(rise) != previous_pixel:
		field_art.queue_redraw()

func draw_field() -> void:
	var extent := Vector2(size_in_tiles) * 32
	var frame := Rect2(Vector2(CORNER_SIZE.x if powered else 0, 0), CORNER_SIZE)
	for corner in [Vector2.ZERO, Vector2(extent.x, 0), Vector2(0, extent.y), extent]:
		field_art.draw_set_transform(corner, 0.0, (extent * 0.5 - corner).sign())
		field_art.draw_texture_rect_region(CORNER, Rect2(Vector2.ZERO, CORNER_SIZE), frame)
	field_art.draw_set_transform(Vector2.ZERO)
	if powered:
		var drift := floori(rise)
		for x in range(20, int(extent.x) - 12, PARTICLE_PITCH):
			var phase := floori(float(x) / PARTICLE_PITCH) * 17 % PARTICLE_PITCH
			for y in range(0, int(extent.y), PARTICLE_PITCH):
				var height := y + posmod(phase - drift, PARTICLE_PITCH)
				if height > 4 and height < extent.y - PARTICLE.get_height() - 4:
					field_art.draw_texture(PARTICLE, Vector2(x, height), Color(1, 1, 1, 0.46))
