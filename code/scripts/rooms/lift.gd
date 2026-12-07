@tool
extends Area2D

const TileArt = preload("res://scripts/rooms/room_tile_art.gd")
const LADDER := preload("res://assets/art/mechanisms/grid/ladder_tiles.png")

@export_enum("弹簧", "梯子/绳索") var style := 0:
	set(value):
		style = value
		if is_node_ready():
			update_art()
@export var lift_speed := 540.0
## 竖井弹簧可以站稳再按跳跃，便于从上间原路下落。
@export var press_to_launch := false
## 梯子从节点向下延伸，长度以地形格计。
@export_range(1, 32) var ladder_tiles := 1:
	set(value):
		ladder_tiles = value
		if is_node_ready():
			update_art()

@export var spring_art: Texture2D
var rebound_time := 0.0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	update_art()
	set_physics_process(false)

func update_art() -> void:
	var height := ladder_tiles * 32.0 if style == 1 else 32.0
	$CollisionShape2D.shape.size = Vector2(32, height)
	$CollisionShape2D.position.y = (height - 32) * 0.5
	$Housing.visible = style == 0
	if spring_art and style == 0:
		$Housing.texture = spring_art
		$Housing.hframes = 3
		$Housing.position = Vector2.ZERO
	queue_redraw()

func restore() -> void:
	rebound_time = 0.0
	if spring_art:
		$Housing.frame = 0
	set_physics_process(false)

func _physics_process(delta: float) -> void:
	rebound_time -= delta
	if rebound_time <= 0.0:
		restore()
	elif rebound_time <= 0.12:
		$Housing.frame = 2

func _draw() -> void:
	if style != 1 or not is_node_ready():
		return
	var collider: CollisionShape2D = $CollisionShape2D
	var size: Vector2 = collider.shape.size
	# Room files may size the climbing area by scaling the entire Lift instance.
	var rows := maxi(1, roundi(size.y * absf(scale.y) / 32.0))
	var row_height := size.y / rows
	var corner := collider.position - size * 0.5
	var theme := TileArt.theme_row(self)
	for index in rows:
		var piece := 0 if index == 0 else (2 if index == rows - 1 else 1)
		var dest := Rect2(corner + Vector2(0, index * row_height), Vector2(size.x, row_height))
		draw_texture_rect_region(LADDER, dest, TileArt.region(piece, theme))

func sample(room) -> void:
	for actor in get_overlapping_bodies():
		if not actor.is_in_group("room_actors") or actor.finished or not room.accepts(self, room.world_of(actor)):
			continue
		if style == 0:
			var launch: bool = actor.velocity.y >= 0 if not press_to_launch else actor.controlled and Input.is_action_just_pressed("jump")
			if launch:
				actor.launch_from_spring(lift_speed)
				if spring_art:
					rebound_time = 0.21
					$Housing.frame = 1
					set_physics_process(true)
		elif style == 1 and actor.controlled and not actor.crouching and Input.is_action_pressed("jump"):
			actor.velocity.y = -lift_speed * 0.4
			actor.last_climb_tick = Engine.get_physics_frames()
