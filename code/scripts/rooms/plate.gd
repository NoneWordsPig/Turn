extends Area2D
const MechanismArt = preload("res://scripts/rooms/mechanism_art.gd")
var skin: MechanismArt

@export var flag: StringName = &"weight"
@export_enum("持续", "一次", "翻转") var mode := 0
@export var required_flag: StringName
@export var accept_player := true
@export var scale_art: SpriteFrames
@export var item_type: StringName = &"box"
@export_storage var reset_on_death := false
var pressed := false

func _ready() -> void:
	skin = MechanismArt.attach(self, "pressure_plate", Vector2(0, -1 if scale_art else -7), scale_art)
	if not scale_art:
		skin.scale.x = 1.75
	$Pad.hide()
	$Label.hide()

func sample(room) -> void:
	var occupied := false
	for other in get_overlapping_bodies():
		if room.accepts(self, room.world_of(other)):
			if (accept_player and other.is_in_group("room_actors")) or (other.is_in_group("crates") and other.item_type == item_type):
				# Area overlap lists can still refer to the dispatch position on
				# the tick when a freight crate arrives in the other world.
				var pad: CollisionShape2D = $CollisionShape2D
				var hull: CollisionShape2D = other.get_node("CollisionShape2D")
				if pad.shape.collide(pad.global_transform, hull.shape, hull.global_transform):
					occupied = true
					break
	occupied = occupied and (not required_flag or room.input_on(required_flag))
	if occupied != pressed or (mode == 0 and room.flag_on(flag) != occupied):
		if mode == 0:
			room.write_flag(flag, occupied, false)
		elif occupied and not pressed:
			room.write_flag(flag, mode == 1 or not room.flag_on(flag), false)
	pressed = occupied
	var action := "press" if occupied else "release"
	skin.show_state("down" if occupied else "up", action, "pressure_plate/" + action)
	$Pad.color = Color.AQUAMARINE if occupied else Color.DARK_ORANGE
