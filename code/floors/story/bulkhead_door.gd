@tool
extends "res://scripts/linked_solid.gd"

## The leaf animates inside a fixed lintel and sill, even while open.
@export var frame_art: Texture2D:
	set(value):
		frame_art = value
		queue_redraw()

func _draw() -> void:
	if not frame_art:
		return
	var extent := size_in_tiles * 32
	var corner := Vector2.ZERO if corner_origin else -extent * 0.5
	var center_x := corner.x + extent.x / 2.0
	for piece in 3:
		var dest := Rect2(center_x + (piece - 1.5) * 32, corner.y - 30, 32, 32)
		draw_texture_rect_region(frame_art, dest, Rect2(piece * 32, 0, 32, 32))
	draw_texture_rect_region(frame_art, Rect2(corner + Vector2(0, extent.y), Vector2(extent.x, 32)), Rect2(96, 0, 32, 32))
