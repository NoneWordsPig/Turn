@tool
extends "res://scripts/rooms/optic.gd"

func use(room) -> void:
	super.use(room)
	room.sound("mechanisms/optic_mirror/rotate" if kind == 1 else "mechanisms/optic_prism/rotate", self, true)
