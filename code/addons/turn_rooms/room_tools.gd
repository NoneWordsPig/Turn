@tool
extends EditorPlugin

const ITEMS := {
	"拉杆": "devices/Lever", "压板": "devices/Plate", "可推箱": "devices/Crate",
	"机关门": "Door", "伸缩桥": "Bridge", "逻辑组合": "devices/Logic",
	"按钮": "devices/Button", "印记": "devices/Token", "地刺": "devices/Spikes", "单向平台": "OneWayPlatform",
	"固定平台": "Platform", "升降／弹簧": "devices/Lift", "光学件": "devices/Optic",
	"换层门": "devices/FloorDoor", "记录": "devices/Record", "终点": "devices/Goal",
}
var details := preload("res://addons/turn_rooms/tile_details.gd").new()
var panel := VBoxContainer.new()
var side := OptionButton.new()
var item := OptionButton.new()
var place := Button.new()
var source := OptionButton.new()
var target := OptionButton.new()
var feedback := Label.new()
const CELL := 32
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
		item.add_item(label)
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
	for caption in ["连接", "断开"]:
		var button := Button.new()
		button.text = caption
		button.pressed.connect(change_link.bind(caption == "连接"))
		links.add_child(button)
	panel.add_child(feedback)
	add_control_to_bottom_panel(panel, "TURN 机关")
	for picker in [source, target]:
		picker.get_popup().about_to_popup.connect(refresh_links)
	panel.visibility_changed.connect(panel_changed)
	scene_changed.connect(scene_switched)
	get_tree().node_added.connect(extend_tooltip)
	scene_switched(EditorInterface.get_edited_scene_root())

func _exit_tree() -> void:
	get_tree().node_added.disconnect(extend_tooltip)
	remove_control_from_bottom_panel(panel)
	panel.free()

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
		feedback.text = "点击格子连续放置，门和桥可拖出矩形。Esc 或右键退出。"

func clear_preview() -> void:
	hovering = false
	dragging = false
	update_overlays()

func tool_changed(_index: int) -> void:
	clear_preview()

func scene_switched(_root: Node) -> void:
	place.button_pressed = false
	place.disabled = room_root() == null
	feedback.text = "选择机关并开启画笔，在 2D 画布点格子或拖出门桥。" if not place.disabled else "请先打开一间房的独立场景。"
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
	if dragging and relative in ["Door", "Bridge"]:
		return Rect2i(stroke_start.min(hover_cell), (stroke_start - hover_cell).abs() + Vector2i.ONE)
	return Rect2i(hover_cell, Vector2i.ONE)

func _forward_canvas_draw_over_viewport(overlay: Control) -> void:
	if not place.button_pressed or not hovering or not room_root():
		return
	if not Rect2(Vector2.ZERO, overlay.size).has_point(overlay.get_local_mouse_position()):
		return
	var cells := brush_cells()
	var transform := canvas_transform_for(brush_world())
	var rect := Rect2(Vector2(cells.position * CELL), Vector2(cells.size * CELL))
	var color := Color("#66dbab") if side.get_selected_id() == 1 else Color("#bda1ff")
	overlay.draw_set_transform_matrix(transform)
	overlay.draw_rect(rect, Color(color, 0.22))
	overlay.draw_rect(rect, color, false, 2.0 / transform.get_scale().x)
	overlay.draw_set_transform_matrix(Transform2D.IDENTITY)
	if dragging and cells.size != Vector2i.ONE:
		overlay.draw_string(ThemeDB.fallback_font, transform * rect.position + Vector2(0, -5),
			"%d × %d" % [cells.size.x, cells.size.y], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, color)

func place_device(world: Node2D, cells: Rect2i) -> void:
	var room := room_root()
	var relative: String = ITEMS[item.get_item_text(item.selected)]
	var base := "res://scenes/" if relative.begins_with("devices/") else "res://components/"
	var device := (load(base + relative + ".tscn") as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node2D
	var corner := Vector2(cells.position * CELL)
	if device.is_in_group("receivers"):
		device.set("corner_origin", true)
		device.set("size_in_tiles", Vector2(cells.size))
		device.position = corner
	elif device.is_in_group("stations") or device.is_in_group("floor_doors"):
		device.position = corner + Vector2(16, 32)
	elif device.is_in_group("crates") or device.is_in_group("plates") or device.is_in_group("hazards"):
		var shape_node := device.get_node("CollisionShape2D") as CollisionShape2D
		var box := shape_node.shape as RectangleShape2D
		device.position = corner + Vector2(16, CELL - box.size.y * 0.5) - shape_node.position
	elif relative in ["OneWayPlatform", "Platform"]:
		# 两种薄平台的站立面都在根节点上方 8 像素。
		device.position = corner + Vector2(16, 8)
	else:
		device.position = corner + Vector2(16, 16)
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
	if device.is_in_group("plates") or (device.is_in_group("stations") and device.get("kind") in [1, 2, 5]) or (device.is_in_group("optics") and device.get("kind") == 3):
		return "flag"
	return ""

func refresh_links() -> void:
	var room := room_root()
	for picker in [source, target]:
		var previous: Variant = picker.get_selected_metadata() if picker.selected >= 0 else null
		picker.clear()
		picker.add_item("选择信号源" if picker == source else "选择受控机关")
		if not room:
			continue
		for world in [room.get_node("Surface"), room.get_node("Inner")]:
			for device in world.get_children():
				var property := output_property(device)
				if picker == target:
					property = "channel" if device.is_in_group("receivers") else ""
					if device.get("inputs") != null:
						property = "inputs"
					if device.is_in_group("hazards"):
						property = "disabled_by"
				if not property:
					continue
				var path := room.get_path_to(device)
				var index: int = picker.item_count
				picker.add_item("%s  [%s]" % [path, str(device.get(property))])
				picker.set_item_metadata(index, path)
				if path == previous:
					picker.select(index)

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
	var field := "disabled_by" if receiver.is_in_group("hazards") else "channel"
	var value: Variant = key if connecting else &""
	if receiver.get("inputs") != null:
		field = "inputs"
		var inputs: PackedStringArray = receiver.get(field).duplicate()
		if connecting and not inputs.has(key):
			inputs.append(key)
		elif not connecting and inputs.has(key):
			inputs.remove_at(inputs.find(key))
		value = inputs
	elif not connecting and receiver.get(field) != key:
		feedback.text = "此接收端当前连接了其他通道或尚未连接。"
		return
	if value == receiver.get(field) and old_key == key:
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
