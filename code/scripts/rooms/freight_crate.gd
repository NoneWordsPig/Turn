extends "res://scripts/rooms/crate.gd"
## 发货与收货复用同一只实体箱。目的地受阻时继续等候，复位时退回原货道。
@export var dispatch_channel: StringName
@export_node_path("Area2D") var receiving_scale: NodePath
@export var blocked_flag: StringName
var dispatch_world: Node2D
var delivered := false

func _ready() -> void:
	super()
	dispatch_world = get_parent()

func evaluate(room) -> void:
	if delivered or not room.input_on(dispatch_channel):
		room.write_flag(blocked_flag, false, false)
		return
	var scale_node: Area2D = room.get_node(receiving_scale)
	var side: int = room.world_of(scale_node)
	var docking_shape: CollisionShape2D = scale_node.get_node("CollisionShape2D")
	var hull: CollisionShape2D = $CollisionShape2D
	var dock_floor := docking_shape.global_transform * docking_shape.shape.get_rect()
	var offset := hull.transform * hull.shape.get_rect()
	var target := Vector2(dock_floor.get_center().x, dock_floor.end.y - offset.end.y - 0.1)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = hull.shape
	query.transform = Transform2D(0.0, target) * hull.transform
	query.collision_mask = side | 4
	query.exclude = [get_rid()]
	var blocked := not get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()
	room.write_flag(blocked_flag, blocked, false)
	if blocked:
		return
	delivered = true
	reparent(scale_node.get_parent())
	global_position = target
	velocity = Vector2.ZERO
	collision_layer = side
	collision_mask = side
	show_world_skin("inner" if side == 2 else room.surface_skin)
	room.set_side(room.side)

func restore() -> void:
	if delivered:
		var room = dispatch_world.get_parent()
		delivered = false
		reparent(dispatch_world)
		var side: int = room.world_of(self)
		collision_layer = side
		collision_mask = side
		show_world_skin("inner" if side == 2 else room.surface_skin)
		room.set_side(room.side)
	super()
