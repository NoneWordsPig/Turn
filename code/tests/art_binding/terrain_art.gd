extends Node2D
## The authored TileMapLayer is the collision map. This sibling only draws its skin.

const GRID := Vector2(32, 32)
@export var floor_row := 10
var tile_sources: Dictionary
var tiles: TileMapLayer


func apply_skin(library, skin: String) -> void:
	tiles = get_parent().get_node("Terrain")
	var folder := "scenes/%s/terrain/" % skin
	for part: String in ["left_00", "center_00", "center_01", "center_02", "right_00", "solo_00", "fill_00"]:
		tile_sources[part] = library.texture(folder + "floor/" + part + ".png")
	tile_sources["wall"] = library.texture(folder + "wall/face_00.png")
	# Preserve an editable fallback if the checkout's source assets are unavailable.
	tiles.self_modulate.a = 0.0 if tile_sources["center_00"] else 1.0
	queue_redraw()


func _draw() -> void:
	if not tiles:
		return
	for cell in tiles.get_used_cells():
		var tile_texture: Texture2D = tile_sources[_part_for(cell)]
		if tile_texture:
			var top_left := to_local(tiles.to_global(tiles.map_to_local(cell))) - GRID * 0.5
			draw_texture(tile_texture, top_left)


func _part_for(cell: Vector2i) -> String:
	if cell.y > floor_row:
		return "fill_00"
	var left := tiles.get_cell_source_id(cell + Vector2i.LEFT) != -1
	var right := tiles.get_cell_source_id(cell + Vector2i.RIGHT) != -1
	if cell.y < floor_row:
		return "solo_00" if not left and not right and tiles.get_cell_source_id(cell + Vector2i.UP) == -1 and tiles.get_cell_source_id(cell + Vector2i.DOWN) == -1 else "wall"
	if not left:
		return "left_00" if right else "solo_00"
	if not right:
		return "right_00"
	return "center_%02d" % posmod(cell.x, 3)
