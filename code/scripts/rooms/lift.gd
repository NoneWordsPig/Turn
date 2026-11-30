@tool
extends Area2D
@export_enum("弹簧", "梯子/绳索") var style := 0:
	set(value):
		style = value
		update_fixture()
@export var lift_speed := 540.0
## 竖井弹簧可以站稳再按跳跃，便于从上间原路下落。
@export var press_to_launch := false
## 梯子从节点向下延伸，长度以地形格计。
@export_range(1, 32) var ladder_tiles := 1:
	set(value):
		ladder_tiles = value
		update_fixture()

func _ready() -> void:
	update_fixture()

func update_fixture() -> void:
	if not is_node_ready():
		return
	var height := ladder_tiles * 32.0 if style == 1 else 32.0
	$CollisionShape2D.shape.size = Vector2(32, height)
	$CollisionShape2D.position.y = (height - 32) * 0.5
	$Housing.visible = style == 0
	$Mark.visible = style == 0
	queue_redraw()

func _draw() -> void:
	if style == 1:
		var bottom := ladder_tiles * 32 - 16
		for x in [-10, 10]:
			draw_line(Vector2(x,-16), Vector2(x,bottom), Color.SLATE_GRAY, 4)
		for y in range(-10,bottom,12):
			draw_line(Vector2(-10,y), Vector2(10,y), Color.LIGHT_STEEL_BLUE, 3)

func sample(room) -> void:
	for actor in get_overlapping_bodies():
		if not actor.is_in_group("room_actors") or not room.accepts(self, room.world_of(actor)):
			continue
		if style == 0:
			var launch: bool = actor.velocity.y >= 0 if not press_to_launch else actor.controlled and Input.is_action_just_pressed("jump")
			if launch:
				actor.launch_from_spring(lift_speed)
		elif style == 1 and actor.controlled and Input.is_action_pressed("jump"):
			actor.velocity.y = -lift_speed * 0.4
