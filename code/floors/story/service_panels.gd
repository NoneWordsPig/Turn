extends Node2D

## Draw recessed access panels beneath the walkable tile lip; leave shafts open.
@export var casing := Color("#28343c")
func _draw() -> void:
	var terrain := get_parent() as TileMapLayer
	for cell in terrain.get_used_cells():
		var tile := terrain.get_cell_atlas_coords(cell)
		var corner := Vector2(cell * 32)
		if tile.y == 1 and tile.x <= 3:
			if tile.x != 1:
				var bolt := corner + Vector2(6 if tile.x == 0 else 25, 8)
				var foot := bolt + Vector2(10 if tile.x == 0 else -10, 12)
				draw_line(bolt, foot, casing.lightened(0.12), 3)
				draw_line(foot, Vector2(foot.x, bolt.y), casing, 3)
				draw_rect(Rect2(foot, Vector2(3, 3)), casing.lightened(0.4))
		elif tile == Vector2i(4, 0) and cell.y < 9:
			draw_rect(Rect2(corner + Vector2(5, 1), Vector2(3, 32)), casing.darkened(0.2))
			draw_rect(Rect2(corner + Vector2(23, 1), Vector2(2, 32)), casing)
			if cell.y % 2 == 0:
				draw_rect(Rect2(corner + Vector2(4, 13), Vector2(22, 4)), casing.lightened(0.15))
	for cell in range(32):
		if terrain.get_cell_source_id(Vector2i(cell,14)) < 0:
			continue
		var x := cell * 32
		draw_rect(Rect2(x, 471, 32,105), casing.darkened(0.37))
		draw_rect(Rect2(x, 471, 32,4), casing.lightened(0.15))
		draw_rect(Rect2(x, 478, 32,6), casing)
		draw_rect(Rect2(x, 493, 32,66), casing.darkened(0.12))
		draw_rect(Rect2(x, 562, 32,3), casing)
		if cell % 4 == 0:
			draw_rect(Rect2(x+2, 493, 2,66), casing.darkened(0.40))
			for y in [498,552]:
				draw_rect(Rect2(x+7,y,3,2), casing.lightened(0.17))
		if cell % 4 == 2:
			for i in 4:
				draw_rect(Rect2(x+5, 506+i*8, 20,3), casing.darkened(0.45))
