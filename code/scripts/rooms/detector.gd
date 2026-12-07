@tool
extends Area2D
const FACE := preload("res://assets/art/mechanisms/grid/detector.png")
@export var flag: StringName
@export var required_flag: StringName
@export var level_wide := false
@export_storage var reset_on_death := false
@export var accept_crates := true
@export var airborne_only := false
@export var face_texture: Texture2D = FACE
@export var face_offset := Vector2.ZERO:
	set(value):
		face_offset = value
		if is_node_ready():
			update_region()
@export var anchor_art: SpriteFrames
var skin: AnimatedSprite2D
@export var show_texture := true:
	set(value):
		show_texture = value
		queue_redraw()
@export_enum("占用期间持续", "进入时触发一帧", "触发后保持") var mode := 0
@export var size_in_tiles := Vector2i.ONE:
	set(value):
		size_in_tiles = value.maxi(1)
		if is_node_ready():
			update_region()
var occupied := false

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if anchor_art:
		skin = preload("res://scripts/rooms/mechanism_art.gd").attach(self, "coupled_anchor", Vector2.ZERO, anchor_art)
	update_region()

func update_region() -> void:
	var size_px := Vector2(size_in_tiles * 32)
	$CollisionShape2D.shape.size = size_px
	$CollisionShape2D.position = size_px * 0.5
	if skin:
		skin.position = size_px * 0.5 + face_offset
	queue_redraw()

func sample(room) -> void:
	var inside := false
	if not required_flag or room.input_on(required_flag):
		for body in get_overlapping_bodies():
			if airborne_only and (not body.is_in_group("room_actors") or body.is_on_floor()):
				continue
			if room.accepts(self, room.world_of(body)) and (body.is_in_group("room_actors") or (accept_crates and body.is_in_group("crates"))):
				inside = true
				break
	if mode == 0:
		room.write_flag(flag, inside, level_wide)
	elif mode == 1:
		room.write_flag(flag, inside and not occupied, level_wide)
	elif inside:
		room.write_flag(flag, true, level_wide)
	if skin:
		skin.show_state("strained" if inside else "idle", "engage" if inside else "settle")
	if occupied != inside:
		occupied = inside
		queue_redraw()

func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, Vector2(size_in_tiles * 32))
	if Engine.is_editor_hint():
		draw_rect(rect, Color(0.35, 0.8, 0.8, 0.12))
		draw_rect(rect, Color("#78aead"), false, 1)
	if show_texture and not anchor_art:
		draw_texture(face_texture, rect.get_center() + face_offset - Vector2(16,16), Color.WHITE if not occupied else Color("#b4ffd4"))
