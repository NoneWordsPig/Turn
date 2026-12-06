extends RefCounted
## All authoring uses 32 px cells. Some scenes are drawn around the centre
## or mounted against an edge, so their Node2D pivot is offset from the corner.
const CELL := 32

static func anchor(node: Node2D) -> Vector2:
	if node.is_in_group("room_actors") or node is Marker2D:
		return Vector2(16,-20)
	if node.is_in_group("stations") or node.is_in_group("floor_doors"):
		return Vector2(16,32)
	if node.is_in_group("hazards"):
		return Vector2(16,16) + node.brush_offset()
	if node.is_in_group("crates") or node.is_in_group("plates"):
		var shape: CollisionShape2D = node.get_node("CollisionShape2D")
		return Vector2(16,CELL - shape.shape.size.y / 2) - shape.position
	if node.is_in_group("optics") or node.get("lift_speed") != null:
		return Vector2(16,16)
	if node.scene_file_path == "res://components/Platform.tscn":
		return Vector2(16,8)
	return Vector2.ZERO

static func aligned(point: Vector2) -> bool:
	return point.is_equal_approx(point.snapped(Vector2(CELL,CELL)))

static func solid_cells(node: Node2D) -> Rect2i:
	var extent := Vector2.ZERO
	var origin := node.position
	if node.is_in_group("receivers") or node.is_in_group("breakables"):
		extent = Vector2(node.size_in_tiles) * CELL
		if node.is_in_group("receivers") and not node.corner_origin:
			origin -= extent / 2
		if node.is_in_group("receivers") and node.artwork == 1:
			extent.y = minf(extent.y, 8.0)
	elif node.is_in_group("movers") or node.scene_file_path == "res://components/Platform.tscn":
		var collider: CollisionShape2D = node.get_node("CollisionShape2D")
		var bounds: Rect2 = collider.shape.get_rect()
		origin += collider.position + bounds.position
		extent = bounds.size
	else:
		return Rect2i()
	var first := Vector2i((origin / CELL).floor())
	return Rect2i(first,Vector2i(((origin + extent) / CELL).ceil()) - first)

static func tile_solid(layer: TileMapLayer, cell: Vector2i) -> bool:
	var data := layer.get_cell_tile_data(cell)
	return data != null and layer.tile_set.get_physics_layers_count() > 0 and data.get_collision_polygons_count(0) > 0
