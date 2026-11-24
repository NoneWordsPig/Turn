extends Area2D
@export_enum("弹簧", "梯子/绳索") var style := 0
@export var lift_speed := 540.0

func sample(room) -> void:
	for actor in get_overlapping_bodies():
		if not actor.is_in_group("room_actors") or actor.awaiting_control or not room.accepts(self, room.world_of(actor)):
			continue
		if style == 0 and actor.velocity.y >= 0:
			actor.velocity.y = -lift_speed
		elif style == 1 and actor.controlled and not actor.crouched and Input.is_action_pressed("jump"):
			actor.velocity.y = -lift_speed * 0.4
