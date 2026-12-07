extends SceneTree
## --script res://tests/validate_level.gd -- res://resources/MyLevel.tres
var problems := PackedStringArray()
const RoomGrid = preload("res://scripts/rooms/room_grid.gd")

func validate_grid(room: Node2D, path: String) -> void:
	for world in [room.get_node("Surface"), room.get_node("Inner")]:
		var occupied := {}
		for node in world.get_children():
			if not node is Node2D:
				continue
			var label := "%s/%s/%s" % [path,world.name,node.name]
			if node is TileMapLayer:
				if node.transform != Transform2D.IDENTITY:
					problems.append(label + " 地形层需要使用房间原点及原始比例")
				for cell in node.get_used_cells():
					if RoomGrid.tile_solid(node,cell):
						claim_cell(occupied,cell,label)
				continue
			if not RoomGrid.aligned(node.position - RoomGrid.anchor(node)):
				problems.append(label + " 摆放点偏离格子")
			var footprint := RoomGrid.solid_cells(node)
			if footprint.size.y * RoomGrid.CELL >= room.bounds.size.y:
				problems.append(label + " 机关占满房间高度")
			if node.get("ladder_tiles") != null and node.style == 1 and node.ladder_tiles * RoomGrid.CELL >= room.bounds.size.y:
				problems.append(label + " 梯子占满房间高度")
			if node.get("size_in_tiles") != null and Vector2(node.size_in_tiles) != Vector2(node.size_in_tiles).round():
				problems.append(label + " 机关尺寸需要整格")
			for x in range(footprint.position.x, footprint.end.x):
				for y in range(footprint.position.y, footprint.end.y):
					claim_cell(occupied,Vector2i(x,y),label)
	for group in [room.get_node("Respawn")] + room.get_node("Entries").get_children():
		for marker in group.get_children():
			if marker is Marker2D and not RoomGrid.aligned(room.to_local(marker.global_position) - RoomGrid.anchor(marker)):
				problems.append("%s/%s/%s 出生点偏离格子" % [path,group.name,marker.name])

func claim_cell(occupied: Dictionary, cell: Vector2i, label: String) -> void:
	if occupied.has(cell):
		problems.append("%s 与 %s 在 %s 重叠" % [label,occupied[cell],cell])
	occupied[cell] = label

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var file := args[0] if args.size() else "res://resources/RelayCircuit.tres"
	var map = load(file)
	if not map or not map.has_method("route_for"):
		push_error("无效的关卡连接表：" + file)
		quit(1)
		return
	validate(map)
	for issue in problems:
		push_error(issue)
	print("%s · %d 项结构错误" % [file, problems.size()])
	quit(1 if problems.size() else 0)

func inspect_room(path: String) -> Dictionary:
	var info := {"entries": [], "exits": [], "writes": [], "reads": [], "level_writes": []}
	var scene = load(path) if ResourceLoader.exists(path) else null
	if not scene is PackedScene:
		problems.append("目标房间不存在：" + path)
		return info
	var room = scene.instantiate()
	for key in ["Surface/A", "Inner/B", "Surface/Terrain", "Inner/Terrain", "Entries/Start/A", "Entries/Start/B", "Respawn/A", "Respawn/B", "HUD/Status", "HUD/Reader/Text", "HUD/Curtain"]:
		if not room.has_node(key):
			problems.append("%s 缺少 %s" % [path, key])
	if room.has_node("Entries"):
		for entry in room.get_node("Entries").get_children():
			if entry.get_node_or_null("A") is Marker2D and entry.get_node_or_null("B") is Marker2D:
				info.entries.append(str(entry.name))
			else:
				problems.append("%s 入口 %s 缺少 A/B 标记" % [path, entry.name])
	var ids := {}
	for world in ["Surface", "Inner"]:
		if not room.has_node(world):
			continue
		for obj in room.get_node(world).get_children():
			if obj is TileMapLayer or obj.is_in_group("room_actors"):
				continue
			if ids.has(obj.name):
				problems.append("%s 重复机关 ID %s" % [path, obj.name])
			ids[obj.name] = true
			if obj.is_in_group("stations") and obj.kind == 0:
				info.exits.append(str(obj.name))
			if (obj.is_in_group("stations") and (obj.kind in [1,2,5] or (obj.kind == 3 and obj.flag))) or obj.is_in_group("plates") or obj.is_in_group("detectors") or (obj.is_in_group("optics") and obj.kind == 3):
				if not obj.flag:
					problems.append("%s/%s 缺少输出标记" % [path,obj.name])
				if obj.get("level_wide") == true:
					info.level_writes.append(str(obj.flag))
				else:
					info.writes.append(str(obj.flag))
			if obj.get("inputs") != null:
				info.writes.append(str(obj.output))
				info.reads.append_array(Array(obj.inputs))
			if obj.is_in_group("receivers") or obj.is_in_group("movers"):
				if obj.channel or obj.get("shuttle") != true:
					info.reads.append(str(obj.channel))
			if obj.get("inlet") != null:
				info.reads.append(str(obj.inlet))
			if obj.get("required_flag"):
				info.reads.append(str(obj.required_flag))
			if obj.is_in_group("hazards") and not obj.mount_path.is_empty():
				var head = obj.get_node_or_null(obj.mount_path)
				if not head or not head.is_in_group("movers") or head.get_parent() != obj.get_parent():
					problems.append("%s/%s 地刺挂载目标无效" % [path, obj.name])
			if obj.get("disabled_by"):
				info.reads.append(str(obj.disabled_by))
	room.free()
	return info

func validate(map) -> void:
	var rooms := {str(map.first_room): {}}
	var neighbours := {}
	if map.layout:
		var scene = load(map.layout) if ResourceLoader.exists(map.layout) else null
		if not scene is PackedScene:
			problems.append("Level 布局不存在")
			return
		var layout = scene.instantiate()
		var rectangles := {}
		for room in layout.get_children():
			if not room.has_method("set_side"):
				continue
			var path: String = room.scene_file_path
			if map.grid_rooms:
				validate_grid(room,path)
			if rectangles.has(path):
				problems.append("重复房间路径：" + path)
			rooms[path] = {}
			rectangles[path] = Rect2(room.position + room.bounds.position, room.bounds.size)
			neighbours[path] = []
		if not rectangles.has(map.first_room):
			problems.append("首房未拼入布局")
		for p in rectangles:
			for q in rectangles:
				if p == q:
					continue
				var r: Rect2 = rectangles[p]
				var t: Rect2 = rectangles[q]
				if r.intersects(t):
					problems.append("房间范围重叠：%s / %s" % [p,q])
				elif r.intersects(t,true) and (minf(r.end.x,t.end.x) > maxf(r.position.x,t.position.x) or minf(r.end.y,t.end.y) > maxf(r.position.y,t.position.y)):
					neighbours[p].append(q)
		layout.free()
	var edges := {}
	var levels := []
	for route in map.routes:
		if not route:
			problems.append("空连接")
			continue
		rooms[route.source_room] = {}
		if not route.next_level:
			rooms[route.target_room] = {}
		elif not ResourceLoader.exists(route.target_room):
			problems.append("目标 Level 不存在：" + route.target_room)
		var key := "%s/%s" % [route.source_room, route.exit_id]
		if edges.has(key):
			problems.append("出口有多个目标：" + key)
		edges[key] = route
	for path in rooms:
		rooms[path] = inspect_room(path)
		levels.append_array(rooms[path].level_writes)
	for recipe in map.recipes:
		if not recipe:
			problems.append("空收集规则")
			continue
		var seen_items := {}
		for id in recipe.items:
			if not levels.has(id) or seen_items.has(id):
				problems.append("无来源或重复的收集物：" + id)
			seen_items[id] = true
		if not recipe.output or recipe.target() <= 0 or recipe.target() > recipe.items.size():
			problems.append("收集数量或输出无效")
		levels.append(str(recipe.output))
		if recipe.fault_flag:
			levels.append(str(recipe.fault_flag))
	for key in edges:
		var r = edges[key]
		if not rooms[r.source_room].exits.has(str(r.exit_id)):
			problems.append("源出口不存在：" + key)
		if not r.next_level and not rooms[r.target_room].entries.has(str(r.entry)):
			problems.append("目标入口不存在：" + str(r.entry))
		if r.required_flag:
			rooms[r.source_room].reads.append(str(r.required_flag))
	var reached := {}
	var todo := [map.first_room]
	while not todo.is_empty():
		var path = todo.pop_back()
		if reached.has(path):
			continue
		reached[path] = true
		todo.append_array(neighbours.get(path, []))
		for r in edges.values():
			if r.source_room == path and not r.next_level:
				todo.append(r.target_room)
	for path in rooms:
		if not reached.has(path):
			problems.append("从首房不可达：" + path)
		for id in rooms[path].exits:
			if not edges.has("%s/%s" % [path,id]):
				problems.append("出口未连接：%s/%s" % [path,id])
		for key in rooms[path].reads:
			var source := str(key).trim_prefix("!")
			if not levels.has(source) and not rooms[path].writes.has(source):
				problems.append("%s 标记没有可用输入：%s" % [path,key])
