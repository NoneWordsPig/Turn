@tool
extends "res://scripts/rooms/optic.gd"

func use(room) -> void:
	super.use(room)
	room.player.animate_handle(self, 1.0 if slash else -1.0)
	room.sound("mechanisms/optic_mirror/rotate" if kind == 1 else "mechanisms/optic_prism/rotate", self, true)
