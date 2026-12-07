extends CharacterBody2D
@export var item_type: StringName = &"box"
@export_storage var reset_on_death := true
@export_range(30, 300) var push_speed := 135.0
var launch_speed := 0.0
var origin: Vector2
const MechanismArt = preload("res://scripts/rooms/mechanism_art.gd")
var skin: MechanismArt
var sliding_left := 0.0

func _ready() -> void:
	origin = position
	skin = MechanismArt.attach(self, "crate")
	# The packed frames have six transparent rows above the 32 × 26 casing.
	skin.offset = $Box.offset
	skin.scale = $Box.scale
	$Box.hide()
	skin.show_state("idle")

func restore() -> void:
	position = origin
	launch_speed = 0.0
	sliding_left = 0
	skin.show_state("idle")
	velocity = Vector2.ZERO

## A shared sled presents its local casing in each world while using one moving collider.
func show_world_skin(world: String) -> void:
	var art_path := "res://assets/art/mechanisms/crate_%s.tres" % world
	if skin.sprite_frames.resource_path == art_path:
		return
	var clip := skin.animation
	var frame_index := skin.frame
	var progress := skin.frame_progress
	skin.sprite_frames = load(art_path)
	skin.play(clip)
	skin.set_frame_and_progress(frame_index, progress)

func _physics_process(delta: float) -> void:
	sliding_left = maxf(0, sliding_left - delta)
	if sliding_left == 0:
		skin.show_state("idle", "", "crate/slide_stop")
	velocity = Vector2(launch_speed, minf(velocity.y + 1250 * delta, 800))
	move_and_slide()
	if is_on_floor() or is_on_wall():
		launch_speed = 0.0
	if position.y > get_parent().get_parent().fall_y():
		restore()

func launch(impulse: Vector2) -> void:
	launch_speed = impulse.x
	velocity = impulse

func push(pusher: CharacterBody2D, direction: float, delta: float) -> float:
	var room = get_parent().get_parent()
	if not room.accepts(self, room.world_of(pusher)):
		return 0.0
	var dx := direction * push_speed * delta
	# Move only as far as the box and any riders can go.
	for actor in get_tree().get_nodes_in_group("room_actors"):
		if actor.collision_mask & collision_layer:
			var contact := KinematicCollision2D.new()
			if actor.test_move(actor.global_transform, Vector2.DOWN * 2, contact) and contact.get_collider() == self:
				if actor.test_move(actor.global_transform, Vector2(dx, 0)):
					return 0.0
	# CharacterBody2D already follows the velocity of its floor.
	var before := position.x
	move_and_collide(Vector2(dx, 0))
	var moved := position.x - before
	if absf(moved) > 0.01:
		sliding_left = 0.06
		skin.show_state("sliding", "", "crate/slide_start")
	return moved
