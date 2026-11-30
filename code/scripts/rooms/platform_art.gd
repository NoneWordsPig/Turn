@tool
extends Node2D

const TileArt = preload("res://scripts/rooms/room_tile_art.gd")
const DECK := preload("res://assets/art/mechanisms/grid/one_way_tiles.png")
const RACK := preload("res://assets/art/mechanisms/grid/rack_tiles.png")

@export var fixed_rack := false

func _draw() -> void:
	var platform := get_parent() as Node2D
	var width: float = platform.get_node("CollisionShape2D").shape.size.x
	var count := maxi(1, roundi(width * absf(platform.scale.x) / 32.0))
	var stride := width / count
	var row := TileArt.theme_row(platform)
	if fixed_rack and count == 1:
		var joint := Rect2(3 * 32, row * 32 + 8, 32, 17)
		draw_texture_rect_region(RACK, Rect2(-width / 2, -8, width, 16), joint)
		return
	for i in count:
		var piece := 0 if i == 0 else (2 if i == count - 1 else 1)
		var rect := Rect2(-width * 0.5 + i * stride, -8, stride, 16 if fixed_rack else 32)
		draw_texture_rect_region(RACK if fixed_rack else DECK, rect, TileArt.region(piece, row))
