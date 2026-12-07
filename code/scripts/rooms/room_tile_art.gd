@tool
extends RefCounted

const WORLDS := ["lab", "live", "store", "inner"]

static func world_name(device: Node) -> String:
	var ancestor := device.get_parent()
	while ancestor:
		if ancestor.name == &"Inner":
			return "inner"
		if ancestor.has_method("world_of"):
			return ancestor.surface_skin
		ancestor = ancestor.get_parent()
	return "lab"

static func theme_row(device: Node) -> int:
	return maxi(0, WORLDS.find(world_name(device)))

static func region(column: int, row: int) -> Rect2:
	return Rect2(column * 32, row * 32, 32, 32)
