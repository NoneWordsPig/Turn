@tool
extends RefCounted

# 四套区域图集遵循 Sync-PixelArt.ps1 的同一排版。碰撞行为从当前 TileData 读取。
const NAMES := [
	["地板中段", "地板左端", "地板右端", "地板中段变体", "地板填充", "墙面"],
	["单向踏板左端", "单向踏板中段", "单向踏板右端", "独立单向踏板", "天花板", "实体薄台"],
	["舷窗玻璃", "独立窗框", "通风格栅", "竖向支柱", "横梁", "梁柱接头"],
	["护栏左端", "护栏中段", "护栏右端", "舱壁面板", "检修盖板", "升降井导轨"],
]
const SHEETS := ["lab.png", "live.png", "store.png", "inner.png"]
var native_tip := RegEx.new()

func _init() -> void:
	# Godot 将字段名本地化，三行中的 ID、坐标和备选编号保持数字格式。
	native_tip.compile(r"^[^\n\d]+(\d+)\s*\n[^\n(]+\((\d+),\s*(\d+)\)\s*\n[^\n\d]+(\d+)\s*$")

func describe(tile_set: TileSet, original: String) -> String:
	var match_tip := native_tip.search(original)
	if not tile_set or not match_tip:
		return original
	var id := match_tip.get_string(1).to_int()
	var pos := Vector2i(match_tip.get_string(2).to_int(), match_tip.get_string(3).to_int())
	var alternative := match_tip.get_string(4).to_int()
	if not tile_set.has_source(id):
		return original
	var atlas := tile_set.get_source(id) as TileSetAtlasSource
	if not atlas or not atlas.texture or not atlas.has_tile(pos) or not atlas.has_alternative_tile(pos, alternative):
		return original
	if atlas.texture.resource_path.get_base_dir() != "res://assets/art" or atlas.texture.resource_path.get_file() not in SHEETS:
		return original
	if pos.y >= NAMES.size() or pos.x >= NAMES[pos.y].size():
		return original
	var tile := atlas.get_tile_data(pos, alternative)
	var solid := false
	var one_way := false
	for layer in tile_set.get_physics_layers_count():
		for polygon in tile.get_collision_polygons_count(layer):
			if tile.is_collision_polygon_one_way(layer, polygon):
				one_way = true
			else:
				solid = true
	var use := "装饰 · 无碰撞，可画在背景装饰层"
	if solid:
		use = "实体 · 会阻挡角色，可画在地形层"
	elif one_way:
		use = "单向平台 · 可从下方跳穿，从上方落脚"
	return "%s · %s\n%s\n%s" % [atlas.resource_name, NAMES[pos.y][pos.x], use, original]
