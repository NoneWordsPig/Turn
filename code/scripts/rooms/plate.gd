extends Area2D
@export var flag: StringName = &"weight"
@export_enum("持续", "一次", "翻转") var mode := 0
@export var accept_player := true
@export var item_type: StringName = &"box"
@export var reset_on_death := false
var pressed := false

func sample(room) -> void:
	var occupied := false
	for other in get_overlapping_bodies():
		if room.accepts(self, room.world_of(other)):
			if (accept_player and other.is_in_group("room_actors")) or (other.is_in_group("crates") and other.item_type == item_type):
				occupied = true
	if occupied != pressed or (mode == 0 and room.flag_on(flag) != occupied):
		if mode == 0:
			room.write_flag(flag, occupied, false)
		elif occupied and not pressed:
			room.write_flag(flag, mode == 1 or not room.flag_on(flag), false)
	pressed = occupied
	$Pad.color = Color.AQUAMARINE if occupied else Color.DARK_ORANGE
