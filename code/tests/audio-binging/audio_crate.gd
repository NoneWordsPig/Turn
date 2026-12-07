extends "res://scripts/rooms/crate.gd"

const GRIP_REACH := 34.0
const GRIP_HEIGHT := 6.0

var contact_frame := -100
var force_frame := -100
var moving := false
var in_contact := false
var straining := false
var previous_x := 0.0

func _ready() -> void:
	super._ready()
	previous_x = position.x

func restore() -> void:
	super.restore()
	previous_x = position.x
	contact_frame = -100
	force_frame = -100
	moving = false
	in_contact = false
	straining = false

func push(pusher: CharacterBody2D, direction: float, delta: float) -> void:
	var room = get_parent().get_parent()
	if not room.accepts(self, room.world_of(pusher)):
		return
	var start_x := global_position.x
	super.push(pusher, direction, delta)
	record_contact(pusher, direction, absf(global_position.x - start_x) > 0.01)

func can_grip(pusher: CharacterBody2D) -> bool:
	var room = get_parent().get_parent()
	var separation := global_position - pusher.global_position
	return (room.player == pusher and (not room.host or room.host.active == room)
		and room.accepts(self, room.world_of(pusher)) and is_on_floor()
		and absf(separation.x) <= GRIP_REACH and absf(separation.y) <= GRIP_HEIGHT)

func move_gripped(pusher: CharacterBody2D, direction: float, delta: float) -> void:
	var start_x := global_position.x
	if direction != 0.0:
		var motion := Vector2(direction * push_speed * delta, 0.0)
		# Check the player's path without the held box, then reuse the box's
		# terrain and rider checks. Both bodies follow the box's actual travel.
		pusher.add_collision_exception_with(self)
		var obstruction := pusher.move_and_collide(motion, true)
		if obstruction:
			motion.x = obstruction.get_travel().x
		super.push(pusher, motion.x / (push_speed * delta), delta)
		pusher.move_and_collide(Vector2(global_position.x - start_x, 0.0))
		pusher.remove_collision_exception_with(self)
	record_contact(pusher, direction, absf(global_position.x - start_x) > 0.01)

func record_contact(pusher: CharacterBody2D, direction: float, moved: bool) -> void:
	contact_frame = Engine.get_physics_frames()
	if direction != 0.0:
		force_frame = contact_frame
	if pusher.has_method("note_crate_action"):
		pusher.note_crate_action(self, direction, moved)

func audio_update(room) -> void:
	var frame := Engine.get_physics_frames()
	var touching := frame - contact_frame <= 1
	var sliding := touching and absf(position.x - previous_x) > 0.01
	var blocked := touching and frame - force_frame <= 1 and not sliding
	if touching != in_contact:
		room.sound("character/pull_push/grip" if touching else "character/pull_push/release", self)
	if blocked and not straining:
		room.sound("character/pull_push/effort", self)
	if sliding != moving:
		room.sound("mechanisms/crate/slide_start" if sliding else "mechanisms/crate/slide_stop", self)
	room.loop("mechanisms/crate/slide_loop", self, sliding)
	in_contact = touching
	moving = sliding
	straining = blocked
	previous_x = position.x
