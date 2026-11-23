extends "res://scripts/rooms/crate.gd"

var contact_frame := -100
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
	moving = false
	in_contact = false
	straining = false

func push(pusher: CharacterBody2D, direction: float, delta: float) -> void:
	var room = get_parent().get_parent()
	if room.accepts(self, room.world_of(pusher)):
		contact_frame = Engine.get_physics_frames()
	super.push(pusher, direction, delta)

func audio_update(room) -> void:
	var touching := Engine.get_physics_frames() - contact_frame <= 1
	var sliding := touching and absf(position.x - previous_x) > 0.01
	var blocked := touching and not sliding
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
