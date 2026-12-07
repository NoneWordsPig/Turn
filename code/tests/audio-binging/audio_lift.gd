extends "res://scripts/rooms/lift.gd"

signal launched

@export var rope := false
@export var zone_height := 32.0
var cooldown := 0

func _ready() -> void:
	var collision := $CollisionShape2D as CollisionShape2D
	var rectangle := collision.shape.duplicate() as RectangleShape2D
	rectangle.size.y = zone_height
	collision.shape = rectangle
	if style == 1:
		$Mark.hide()
	queue_redraw()

func _draw() -> void:
	if style != 1:
		return
	var top := -zone_height * 0.5
	var bottom := zone_height * 0.5
	if rope:
		draw_line(Vector2(0, top), Vector2(0, bottom), Color("#e3ae69"), 4.0)
		return
	for edge in [-8.0, 8.0]:
		draw_line(Vector2(edge, top), Vector2(edge, bottom), Color("#91adb7"), 2.0)
	for index in floori(zone_height / 12.0):
		var y := top + 6.0 + index * 12.0
		draw_line(Vector2(-8, y), Vector2(8, y), Color("#91adb7"), 2.0)

func sample(room) -> void:
	var overlaps: Array[Node2D] = get_overlapping_bodies()
	var vertical := {}
	for actor in overlaps:
		if actor.is_in_group("room_actors") and not actor.awaiting_control and room.accepts(self, room.world_of(actor)):
			vertical[actor] = actor.velocity.y
	super.sample(room)
	var climbing := false
	for actor in vertical:
		if style == 0 and vertical[actor] >= 0.0 and actor.velocity.y == -lift_speed:
			launched.emit()
			room.sound("mechanisms/spring/launch", self, true)
		elif style == 1 and actor.controlled and not actor.crouched and Input.is_action_pressed("jump"):
			climbing = true
	if climbing and cooldown <= 0:
		room.sound("character/climbing/rope_grip" if rope else "character/climbing/ladder_step", self)
		cooldown = 17
	elif climbing:
		cooldown -= 1
	else:
		cooldown = 0
