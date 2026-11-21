extends CharacterBody2D
@export var item_type: StringName = &"box"
@export var reset_on_death := true
@export_range(30, 300) var push_speed := 135.0
var origin: Vector2

func _ready() -> void:
	origin = position

func restore() -> void:
	position = origin
	velocity = Vector2.ZERO

func _physics_process(delta: float) -> void:
	velocity = Vector2(0, minf(velocity.y + 1250 * delta, 800))
	move_and_slide()
	if position.y > get_parent().get_parent().fall_limit:
		restore()

func push(pusher: CharacterBody2D, direction: float, delta: float) -> void:
	var room = get_parent().get_parent()
	if not room.accepts(self, room.world_of(pusher)):
		return
	var dx := direction * push_speed * delta
	# Move only as far as the box and any riders can go.
	for actor in get_tree().get_nodes_in_group("room_actors"):
		if actor.collision_mask & collision_layer:
			var contact := KinematicCollision2D.new()
			if actor.test_move(actor.global_transform, Vector2.DOWN * 2, contact) and contact.get_collider() == self:
				if actor.test_move(actor.global_transform, Vector2(dx, 0)):
					return
	# CharacterBody2D already follows the velocity of its floor.
	move_and_collide(Vector2(dx, 0))
