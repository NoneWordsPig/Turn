@tool
extends EditorPlugin

const ITEMS := {
	"拉杆": "devices/Lever", "压板": "devices/Plate", "可推箱": "devices/Crate",
	"机关门": "Door", "伸缩桥": "Bridge", "逻辑组合": "devices/Logic",
	"按钮": "devices/Button", "印记": "devices/Token",
	"刺（朝上）": "devices/Spikes", "刺（朝右）": "devices/SpikesRight",
	"刺（朝下）": "devices/SpikesDown", "刺（朝左）": "devices/SpikesLeft",
	"单向平台": "OneWayPlatform",
	"水池／火池": "devices/Basin",
	"活塞": "devices/Piston", "电梯": "devices/Elevator", "侦测器": "devices/Detector",
	"失效平台": "devices/FadingPlatform", "易碎地板": "devices/FragileFloor", "易碎墙壁": "devices/FragileWall",
	"固定平台": "Platform", "升降／弹簧": "devices/Lift",
	"激光发射器": "devices/LaserEmitter", "反光镜": "devices/LaserMirror",
	"分光棱镜": "devices/BeamSplitter", "激光接收器": "devices/LaserReceiver",
	"邻房入光口": "devices/BeamInlet",
	"换层门": "devices/FloorDoor", "记录": "devices/Record", "终点": "devices/Goal",
}
const BRUSH_ICONS := preload("res://assets/art/mechanisms/grid/brush_icons.png")
# 图集从左到右、从上到下每五个一行。菜单顺序可独立调整。
const ICON_ORDER := [
	"拉杆", "压板", "可推箱", "机关门", "伸缩桥",
	"逻辑组合", "按钮", "印记", "刺（朝上）", "单向平台",
	"活塞", "电梯", "侦测器", "失效平台", "易碎地板",
	"易碎墙壁", "固定平台", "升降／弹簧", "激光发射器", "反光镜",
	"分光棱镜", "激光接收器", "换层门", "记录", "终点",
]
const SPIKE_ICON_TURNS := {"刺（朝右）": 1, "刺（朝下）": 2, "刺（朝左）": 3}
var invert := CheckButton.new()
var details := preload("res://addons/turn_rooms/tile_details.gd").new()
var panel := VBoxContainer.new()
var side := OptionButton.new()
var item := OptionButton.new()
var place := Button.new()
var source := OptionButton.new()
var target := OptionButton.new()
var feedback := Label.new()
var overview := ItemList.new()
var badges := CheckButton.new()
var numbers := {}
const RECT_BRUSH := ["Door", "Bridge", "OneWayPlatform", "devices/Basin", "devices/FadingPlatform", "devices/FragileFloor", "devices/FragileWall", "devices/Detector"]
const CELL := 32
const RoomGrid = preload("res://scripts/rooms/room_grid.gd")
var hover_cell := Vector2i.ZERO
var stroke_start := Vector2i.ZERO
var hovering := false
var dragging := false

func _enter_tree() -> void:
	var tools := HBoxContainer.new()
	panel.add_child(tools)
	side.add_item("表世界", 1)
	side.add_item("里世界", 2)
	tools.add_child(side)
	for label in ITEMS:
		item.add_icon_item(brush_icon(label), label)
	tools.add_child(item)
	place.text = "机关画笔"
	place.toggle_mode = true
	place.toggled.connect(arm_placement)
	side.item_selected.connect(tool_changed)
	item.item_selected.connect(tool_changed)
	tools.add_child(place)
	var links := HBoxContainer.new()
	panel.add_child(links)
	source.tooltip_text = "发送信号的机关"
	target.tooltip_text = "接收信号的机关"
	links.add_child(source)
	var arrow := Label.new()
	arrow.text = "→"
	links.add_child(arrow)
	links.add_child(target)
	invert.text = "反向"
	invert.tooltip_text = "接收端读取这个信号的相反值"
	links.add_child(invert)
	for caption in ["连接", "断开"]:
		var button := Button.new()
		button.text = caption
		button.pressed.connect(change_link.bind(caption == "连接"))
		links.add_child(button)
	for caption in ["挂载地刺", "卸下地刺"]:
		var button := Button.new()
		button.text = caption
		button.tooltip_text = "场景树中 Ctrl 多选同侧地刺和活塞／电梯；卸下时只选地刺"
		button.pressed.connect(change_mount.bind(caption == "挂载地刺"))
		tools.add_child(button)
	badges.text = "画布编号"
	badges.button_pressed = true
	badges.toggled.connect(func(_on: bool): update_overlays())
	tools.add_child(badges)
	var row_label := Label.new()
	row_label.text = "列表行数"
	links.add_child(row_label)
	var rows := SpinBox.new()
	rows.min_value = 3
	rows.max_value = 24
	rows.value = EditorInterface.get_editor_settings().get_project_metadata("turn_rooms", "overview_rows", 8)
	rows.value_changed.connect(resize_overview)
	links.add_child(rows)
	resize_overview(rows.value)
	overview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	overview.item_selected.connect(inspect_row)
	panel.add_child(overview)
	panel.add_child(feedback)
	set_force_draw_over_forwarding_enabled()
	get_undo_redo().version_changed.connect(refresh_links, CONNECT_DEFERRED)
	add_control_to_bottom_panel(panel, "TURN 机关")
	for picker in [source, target]:
		picker.get_popup().about_to_popup.connect(refresh_links)
	panel.visibility_changed.connect(panel_changed)
	scene_changed.connect(scene_switched)
	get_tree().node_added.connect(extend_tooltip)
	scene_switched(EditorInterface.get_edited_scene_root())

func brush_icon(label: String) -> Texture2D:
	if label == "邻房入光口":
		label = "激光发射器"
	if label == "水池／火池":
		return EditorInterface.get_editor_theme().get_icon("GPUParticles2D", "EditorIcons")
	var turns: int = SPIKE_ICON_TURNS.get(label, 0)
	var cell := ICON_ORDER.find("刺（朝上）" if turns > 0 else label)
	var region := Rect2i((cell % 5) * 32, floori(cell / 5.0) * 32, 32, 32)
	if turns > 0:
		var pixels: Image = BRUSH_ICONS.get_image().get_region(region)
		for i in turns:
			pixels.rotate_90(CLOCKWISE)
		return ImageTexture.create_from_image(pixels)
	var icon := AtlasTexture.new()
	icon.atlas = BRUSH_ICONS
	icon.region = Rect2(region)
	return icon

func _exit_tree() -> void:
	get_tree().node_added.disconnect(extend_tooltip)
	remove_control_from_bottom_panel(panel)
	panel.free()

func resize_overview(rows: float) -> void:
	var row_height := overview.get_theme_font("font").get_height(overview.get_theme_font_size("font_size"))
	overview.custom_minimum_size.y = rows * (row_height + overview.get_theme_constant("v_separation")) + 8
	EditorInterface.get_editor_settings().set_project_metadata("turn_rooms", "overview_rows", int(rows))

func room_root() -> Node:
	var room := EditorInterface.get_edited_scene_root()
	return room if room and room.has_method("set_side") and room.has_node("Surface") and room.has_node("Inner") else null

func _handles(object: Object) -> bool:
	return object is Node2D and room_root() != null

func arm_placement(armed: bool) -> void:
	clear_preview()
	if armed and room_root():
		# 退出图块画笔，让下一次点击交给机关放置工具。
		EditorInterface.get_selection().clear()
		EditorInterface.get_selection().add_node(room_root())
		EditorInterface.edit_node(room_root())
		feedback.text = "点击格子连续放置，门、桥和破碎机关可拖出矩形。Esc 或右键退出。"

func clear_preview() -> void:
	hovering = false
	dragging = false
	update_overlays()

func tool_changed(_index: int) -> void:
	clear_preview()

func scene_switched(_root: Node) -> void:
	place.button_pressed = false
	place.disabled = room_root() == null
	feedback.text = "选择机关并开启画笔，在 2D 画布点格子或拖出矩形。" if not place.disabled else "打开独立房间可连线和放置。楼层总图中点机关行可打开所属房间。"
	refresh_links()

func panel_changed() -> void:
	if panel.is_visible_in_tree():
		scene_switched(EditorInterface.get_edited_scene_root())
	else:
		place.button_pressed = false

func _forward_canvas_gui_input(event: InputEvent) -> bool:
	if not place.button_pressed or not room_root():
		return false
	if (event is InputEventKey and event.keycode == KEY_ESCAPE
			or event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed):
		place.button_pressed = false
		return true
	if not event is InputEventMouseMotion and not event is InputEventMouseButton:
		return false
	var world := brush_world()
	var local_point: Vector2 = canvas_transform_for(world).affine_inverse() * event.position
	hover_cell = Vector2i((local_point / CELL).floor())
	hovering = true
	update_overlays()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not world.is_visible_in_tree():
			dragging = false
			feedback.text = "请在场景树打开 %s 的眼睛，再点击画布。" % world.name
			return true
		if event.pressed:
			stroke_start = hover_cell
			dragging = true
		elif dragging:
			var cells := brush_cells()
			dragging = false
			place_device(world, cells)
		return true
	return false

func brush_world() -> Node2D:
	return room_root().get_node("Surface" if side.get_selected_id() == 1 else "Inner")

func canvas_transform_for(world: Node2D) -> Transform2D:
	return world.get_viewport().global_canvas_transform * world.get_global_transform_with_canvas()

func brush_cells() -> Rect2i:
	var relative: String = ITEMS[item.get_item_text(item.selected)]
	if dragging and relative in RECT_BRUSH:
		var cells := Rect2i(stroke_start.min(hover_cell), (stroke_start - hover_cell).abs() + Vector2i.ONE)
		if relative == "Bridge":
			cells.position.y = stroke_start.y
			cells.size.y = 1
		elif relative == "Door":
			cells.size.y = mini(4, cells.size.y)
		elif room_root():
			cells.size.y = mini(cells.size.y, maxi(1, floori(room_root().bounds.size.y / CELL) - 1))
		return cells
	return Rect2i(hover_cell, Vector2i.ONE)

func _forward_canvas_draw_over_viewport(overlay: Control) -> void:
	if not place.button_pressed or not hovering or not room_root():
		return
	if not Rect2(Vector2.ZERO, overlay.size).has_point(overlay.get_local_mouse_position()):
		return
	var cells := brush_cells()
	var transform := canvas_transform_for(brush_world())
	var rect := Rect2(Vector2(cells.position * CELL), Vector2(cells.size * CELL))
	if ITEMS[item.get_item_text(item.selected)] == "Bridge":
		rect.size.y = 8
	var color := Color("#66dbab") if side.get_selected_id() == 1 else Color("#bda1ff")
	overlay.draw_set_transform_matrix(transform)
	overlay.draw_rect(rect, Color(color, 0.22))
	overlay.draw_rect(rect, color, false, 2.0 / transform.get_scale().x)
	overlay.draw_set_transform_matrix(Transform2D.IDENTITY)
	if dragging and cells.size != Vector2i.ONE:
		overlay.draw_string(ThemeDB.fallback_font, transform * rect.position + Vector2(0, -5),
			"%d × %d" % [cells.size.x, cells.size.y], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, color)

func occupied_by_solid(world: Node2D, cells: Rect2i) -> bool:
	for node in world.get_children():
		if node is TileMapLayer:
			for x in range(cells.position.x, cells.end.x):
				for y in range(cells.position.y, cells.end.y):
					var centre := world.to_global((Vector2(x,y) + Vector2(0.5,0.5)) * CELL)
					if RoomGrid.tile_solid(node, node.local_to_map(node.to_local(centre))):
						return true
		elif node is Node2D and RoomGrid.solid_cells(node).intersects(cells):
			return true
	return false

func place_device(world: Node2D, cells: Rect2i) -> void:
	var room := room_root()
	var relative: String = ITEMS[item.get_item_text(item.selected)]
	if relative == "OneWayPlatform":
		if occupied_by_solid(world, cells):
			feedback.text = "这块已有实体地形或平台。请先擦除占用的格子。"
			return
		var terrain := world.get_node("Terrain") as TileMapLayer
		var source := 0
		if world.name == &"Surface":
			if "/01_living/" in room.scene_file_path:
				source = 1
			elif "/03_storage/" in room.scene_file_path:
				source = 2
		if not terrain.tile_set.has_source(source):
			source = terrain.tile_set.get_source_id(0)
		var atlas := terrain.tile_set.get_source(source) as TileSetAtlasSource
		var tile := Vector2i(0, 1)
		if not atlas or not atlas.has_tile(tile) or atlas.get_tile_data(tile, 0).get_collision_polygons_count(0)==0 or not atlas.get_tile_data(tile, 0).is_collision_polygon_one_way(0, 0):
			feedback.text = "请在图块面板选择带单向碰撞的图块。"
			return
		var undo := get_undo_redo()
		undo.create_action("绘制单向地形", UndoRedo.MERGE_DISABLE, room)
		for x in range(cells.position.x, cells.end.x):
			for y in range(cells.position.y, cells.end.y):
				var pos := terrain.local_to_map(terrain.to_local(world.to_global(Vector2(x + 0.5, y + 0.5) * CELL)))
				undo.add_do_method(terrain, "set_cell", pos, source, tile)
				undo.add_undo_method(terrain, "set_cell", pos, terrain.get_cell_source_id(pos), terrain.get_cell_atlas_coords(pos), terrain.get_cell_alternative_tile(pos))
		undo.commit_action()
		return
	var base := "res://scenes/" if relative.begins_with("devices/") else "res://components/"
	var device := (load(base + relative + ".tscn") as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node2D
	var corner := Vector2(cells.position * CELL)
	if device.is_in_group("receivers"):
		device.set("corner_origin", true)
		device.set("size_in_tiles", Vector2(cells.size))
		device.position = corner
	elif relative == "devices/Basin":
		device.set("cells", cells.size)
		device.set("fire", world.name == &"Inner")
		device.position = corner
	elif device.is_in_group("movers"):
		device.position = corner
	elif device.is_in_group("breakables") or device.is_in_group("detectors"):
		device.set("size_in_tiles", cells.size)
		device.position = corner
	else:
		device.position = corner + RoomGrid.anchor(device)
	var footprint := RoomGrid.solid_cells(device)
	if footprint.has_area() and occupied_by_solid(world, footprint):
		device.free()
		feedback.text = "实体地形或平台已占用这些格子。请移动画笔，或先擦除原有碰撞。"
		return
	for existing in world.get_children():
		if existing.scene_file_path == device.scene_file_path and existing.position.is_equal_approx(device.position):
			device.free()
			feedback.text = "该位置已有同类机关。选中原机关可在检查器调整。"
			return
	var stem := relative.get_file()
	var name_text := stem
	var number := 1
	while world.has_node(NodePath(name_text)):
		number += 1
		name_text = stem + str(number)
	device.name = name_text
	refresh_links()
	device.set_meta("device_id", next_number(numbers.values()))
	var output := output_property(device)
	if output:
		device.set(output, StringName("%s_%s_%s" % [room.name, world.name, device.name]))
	var history := get_undo_redo()
	history.create_action("放置" + item.get_item_text(item.selected), UndoRedo.MERGE_DISABLE, room)
	history.add_do_method(world, "add_child", device)
	history.add_do_method(device, "set_owner", room)
	history.add_undo_method(world, "remove_child", device)
	history.add_do_reference(device)
	history.commit_action()
	EditorInterface.get_selection().clear()
	EditorInterface.get_selection().add_node(device)
	EditorInterface.edit_node(device)
	refresh_links()
	feedback.text = "%s 已放置。继续点格，或按 Esc 结束。" % device.name

func output_property(device: Node) -> String:
	if device.get("output") != null and device.get("inputs") != null:
		return "output"
	if device.is_in_group("detectors") or device.is_in_group("plates") or (device.is_in_group("stations") and device.get("kind") in [1, 2, 3, 5]) or (device.is_in_group("optics") and device.get("kind") == 3):
		return "flag"
	return ""

func input_property(device: Node) -> String:
	if device.get("inlet") != null:
		return "inlet"
	if device.is_in_group("receivers") or device.is_in_group("movers"):
		return "channel"
	if device.get("inputs") != null:
		return "inputs"
	if device.is_in_group("hazards"):
		return "disabled_by"
	if device.is_in_group("optics") and device.get("kind") not in [1, 2, 3]:
		return ""
	if device.get("required_flag") != null:
		return "required_flag"
	return ""

func next_number(used: Array) -> int:
	var number := 1
	while used.has(number):
		number += 1
	return number

func collect_devices(room: Node, scene: Node) -> Array[Node]:
	var local_numbers := {}
	var devices: Array[Node] = []
	for world in [room.get_node("Surface"), room.get_node("Inner")]:
		for device in world.get_children():
			if not device is Node2D or device.is_in_group("room_actors"):
				continue
			if device.scene_file_path.is_empty() and not (input_property(device) or output_property(device)):
				continue
			devices.append(device)
			var saved := int(device.get_meta("device_id", 0))
			if saved > 0 and not local_numbers.values().has(saved):
				local_numbers[device] = saved
	for device in devices:
		if not local_numbers.has(device):
			local_numbers[device] = next_number(local_numbers.values())
		numbers[scene.get_path_to(device)] = local_numbers[device]
	return devices

func inspect_row(index: int) -> void:
	var scene := EditorInterface.get_edited_scene_root()
	if scene:
		var entry: Variant = overview.get_item_metadata(index)
		if entry is Resource:
			EditorInterface.edit_resource(entry)
			return
		var node := scene.get_node_or_null(entry)
		if node and not room_root():
			EditorInterface.open_scene_from_path(node.get_parent().get_parent().scene_file_path)
			return
		if node:
			EditorInterface.get_selection().clear()
			EditorInterface.get_selection().add_node(node)
			EditorInterface.edit_node(node)

func _forward_canvas_force_draw_over_viewport(overlay: Control) -> void:
	var room := room_root()
	if not room or not panel.is_visible_in_tree() or not badges.button_pressed:
		return
	for path: NodePath in numbers:
		var device := room.get_node_or_null(path) as Node2D
		if device and device.is_visible_in_tree():
			var point := canvas_transform_for(device).origin + Vector2(3, -6)
			if device.is_in_group("hazards") and not NodePath(device.get("mount_path")).is_empty():
				var head := device.get_node_or_null(device.get("mount_path")) as Node2D
				if head:
					overlay.draw_dashed_line(point, canvas_transform_for(head).origin, Color("#e9bc7c"), 1.5, 5)
			var label := "#%d" % numbers[path]
			overlay.draw_string_outline(ThemeDB.fallback_font, point, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 4, Color.BLACK)
			overlay.draw_string(ThemeDB.fallback_font, point, label, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)

func reaches(sender: Node, receiver: Node) -> bool:
	return sender.get("level_wide") == true or sender.get_parent().get_parent() == receiver.get_parent().get_parent()

func refresh_links() -> void:
	var room := room_root()
	var scene := EditorInterface.get_edited_scene_root()
	numbers.clear()
	var devices: Array[Node] = []
	if room:
		devices = collect_devices(room, scene)
	elif scene:
		for child in scene.get_children():
			if child.has_method("set_side") and child.has_node("Surface") and child.has_node("Inner"):
				devices.append_array(collect_devices(child, scene))
	var senders := {}
	var listeners := {}
	var inputs_by_path := {}
	for device in devices:
		var path := scene.get_path_to(device)
		var output := output_property(device)
		if output and device.get(output):
			var signal_key := str(device.get(output))
			if not senders.has(signal_key):
				senders[signal_key] = []
			senders[signal_key].append(device)
		var field := input_property(device)
		var keys := PackedStringArray()
		if field == "inputs":
			keys = device.get(field)
		elif field and device.get(field):
			keys.append(str(device.get(field)))
		inputs_by_path[path] = keys
		for expression in keys:
			var key := expression.trim_prefix("!")
			if not listeners.has(key):
				listeners[key] = []
			listeners[key].append(device)
	var map = room.get("preview_map") if room else (scene.get("map") if scene else null)
	overview.clear()
	for device in devices:
		var path := scene.get_path_to(device)
		var info := "#%d %s" % [numbers[path], path]
		var field := output_property(device)
		if input_property(device):
			var inputs: PackedStringArray = inputs_by_path[path]
			var incoming := PackedStringArray()
			for expression in inputs:
				var key := expression.trim_prefix("!")
				var origins := PackedStringArray()
				for sender: Node in senders.get(key, []):
					if reaches(sender, device):
						var sender_path := scene.get_path_to(sender)
						origins.append("#%d %s" % [numbers[sender_path], sender_path])
				if map is TurnLevelMap:
					for recipe in map.recipes:
						if recipe and str(recipe.output) == key:
							origins.append("收集规则")
				incoming.append("%s%s (%s)" % ["反向 " if expression.begins_with("!") else "", key, "、".join(origins) if not origins.is_empty() else "当前视图无信号源"])
			info += "    输入 " + (", ".join(incoming) if not incoming.is_empty() else "未连接")
		if device.is_in_group("hazards") and not NodePath(device.get("mount_path")).is_empty():
			var mount := device.get_node_or_null(device.get("mount_path"))
			info += "    挂载 " + ("#%s %s" % [numbers.get(scene.get_path_to(mount), "?"), mount.name] if mount else "目标缺失")
		if device.is_in_group("collectors"):
			info += "    收集进度 " + str(device.get("output"))
		if field:
			var key := str(device.get(field))
			var sinks := PackedStringArray()
			for sink: Node in listeners.get(key, []):
				if reaches(device, sink):
					var sink_path := scene.get_path_to(sink)
					sinks.append("%s#%d %s" % ["反向 " if inputs_by_path[sink_path].has("!" + key) else "", numbers[sink_path], sink_path])
			if map is TurnLevelMap and device.get("level_wide") == true and key:
				for recipe in map.recipes:
					if recipe and recipe.items.has(key):
						sinks.append("收集规则 " + str(recipe.output))
			info += "    输出 %s → %s" % [key, "、".join(sinks) if not sinks.is_empty() else "当前视图无接收端"]
		var index := overview.add_item(info)
		overview.set_item_metadata(index, path)
	if map is TurnLevelMap:
		for recipe in map.recipes:
			if not recipe:
				continue
			var outputs := PackedStringArray()
			for sink: Node in listeners.get(str(recipe.output), []):
				var path := scene.get_path_to(sink)
				outputs.append("#%d %s" % [numbers[path], path])
			var row := overview.add_item("收集规则  %s → %s → %s" % [", ".join(recipe.items), recipe.output,
				"、".join(outputs) if not outputs.is_empty() else "当前视图无接收端"])
			overview.set_item_metadata(row, recipe)
		for route in map.routes:
			if route and route.required_flag:
				var row := overview.add_item("出口条件  %s → %s / %s" % [route.required_flag, route.source_room.get_file(), route.exit_id])
				overview.set_item_metadata(row, route)
	for picker in [source, target]:
		var previous: Variant = picker.get_selected_metadata() if picker.selected >= 0 else null
		picker.clear()
		picker.add_item("选择信号源" if picker == source else "选择受控机关")
		if not room:
			continue
		for device in devices:
			var field := output_property(device) if picker == source else input_property(device)
			if not field:
				continue
			var path := scene.get_path_to(device)
			var index: int = picker.item_count
			picker.add_item("#%d %s  [%s]" % [numbers[path], path, str(device.get(field))])
			picker.set_item_metadata(index, path)
			if path == previous:
				picker.select(index)
	update_overlays()

func change_link(connecting: bool) -> void:
	var room := room_root()
	if not room or source.selected <= 0 or target.selected <= 0:
		feedback.text = "先选择信号源和受控机关。"
		return
	var sender := room.get_node_or_null(source.get_selected_metadata())
	var receiver := room.get_node_or_null(target.get_selected_metadata())
	if not sender or not receiver or sender == receiver:
		feedback.text = "请选择两个不同的现有机关。"
		refresh_links()
		return
	var output := output_property(sender)
	if not output:
		refresh_links()
		return
	var old_key := StringName(sender.get(output))
	var key := old_key if old_key else StringName("%s_%s_%s" % [room.name, sender.get_parent().name, sender.name])
	var field := input_property(receiver)
	if not field:
		refresh_links()
		return
	var expression := StringName(("!" if invert.button_pressed else "") + String(key))
	var value: Variant = expression if connecting else &""
	if receiver.get("inputs") != null:
		field = "inputs"
		var inputs: PackedStringArray = receiver.get(field).duplicate()
		for old in [String(key), "!" + String(key)]:
			if inputs.has(old):
				inputs.remove_at(inputs.find(old))
		if connecting:
			inputs.append(expression)
		value = inputs
	elif not connecting and String(receiver.get(field)).trim_prefix("!") != String(key):
		feedback.text = "此接收端当前连接了其他通道或尚未连接。"
		return
	if value == receiver.get(field) and (not connecting or old_key == key):
		feedback.text = "通道已是所选状态。"
		return
	var history := get_undo_redo()
	history.create_action("设置机关连接", UndoRedo.MERGE_DISABLE, room)
	if connecting and not old_key:
		history.add_do_property(sender, output, key)
		history.add_undo_property(sender, output, old_key)
	history.add_do_property(receiver, field, value)
	history.add_undo_property(receiver, field, receiver.get(field))
	history.commit_action()
	feedback.text = "%s → %s · %s" % [sender.name, receiver.name, "已连接" if connecting else "已断开"]
	refresh_links()

func change_mount(attach: bool) -> void:
	var room := room_root()
	if not room:
		return
	var spike: Node2D
	var head: Node2D
	for node in EditorInterface.get_selection().get_selected_nodes():
		if node.is_in_group("hazards") and not spike:
			spike = node
		elif node.is_in_group("movers") and not head:
			head = node
		else:
			feedback.text = "一次选择一枚地刺和一个移动头。"
			return
	if not spike or not room.is_ancestor_of(spike) or (attach and (not head or head.get_parent() != spike.get_parent())):
		feedback.text = "请在场景树 Ctrl 多选同侧的地刺与活塞／电梯。卸下时只需选地刺。"
		return
	var path := spike.get_path_to(head) if attach else NodePath()
	var history := get_undo_redo()
	history.create_action("调整地刺挂载", UndoRedo.MERGE_DISABLE, room)
	history.add_do_property(spike, "mount_path", path)
	history.add_undo_property(spike, "mount_path", spike.get("mount_path"))
	history.commit_action()
	refresh_links()
	feedback.text = "%s 已挂到 %s" % [spike.name, head.name] if attach else "地刺已卸下"

func extend_tooltip(node: Node) -> void:
	if not node is Label or node.theme_type_variation != &"TooltipLabel":
		return
	var ancestor := node.get_parent()
	while ancestor and ancestor.get_class() != "TileAtlasView":
		ancestor = ancestor.get_parent()
	if not ancestor:
		return
	var edited := EditorInterface.get_inspector().get_edited_object()
	if edited is TileSet:
		node.text = details.describe(edited, node.text)
		return
	if edited is TileSetAtlasSource:
		for path in ["res://assets/tiles/Surface.tres", "res://assets/tiles/Inner.tres"]:
			var tiles := load(path) as TileSet
			for index in tiles.get_source_count():
				if tiles.get_source(tiles.get_source_id(index)) == edited:
					node.text = details.describe(tiles, node.text)
					return
	for selected in EditorInterface.get_selection().get_selected_nodes():
		if selected is TileMapLayer:
			node.text = details.describe(selected.tile_set, node.text)
			return
