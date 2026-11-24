extends Node

signal clip_played(event_id: String, variant: int, previewing: bool)

const ASSET_ROOT := "res://tests/audio-binging/audio"
const SHOT_DB := -9.0
const LOOP_DB := -18.0
const SURFACE_LABELS := {
	"character/running/footstep": ["草土", "砂砾", "石面", "木板"],
	"character/jumping/land": ["草土", "砂砾", "石面"],
}

var catalog := {}
var choices := {}
var loops := {}
var transition_voices := {}
var streams := {}
var groups := PackedStringArray()
var group_picker: OptionButton
var event_picker: OptionButton
var variant_picker: OptionButton
var preview_player: AudioStreamPlayer
var panel: PanelContainer
var live_label: Label
var description: Label

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for category in ["character", "mechanisms"]:
		var category_path := ASSET_ROOT.path_join(category)
		for folder in ResourceLoader.list_directory(category_path):
			if not folder.ends_with("/"):
				continue
			var group: String = category.path_join(folder.trim_suffix("/"))
			var group_path := ASSET_ROOT.path_join(group)
			var has_events := false
			for event_dir in ResourceLoader.list_directory(group_path):
				if not event_dir.ends_with("/"):
					continue
				var event: String = group.path_join(event_dir.trim_suffix("/"))
				var variants: Array[String] = []
				for file in ResourceLoader.list_directory(ASSET_ROOT.path_join(event)):
					if file.get_extension() in ["wav", "ogg"]:
						variants.append(file)
				variants.sort_custom(func(first: String, second: String) -> bool:
					return first.get_basename().trim_prefix("备选").to_int() < second.get_basename().trim_prefix("备选").to_int()
				)
				if not variants.is_empty():
					catalog[event] = variants
					has_events = true
			if has_events:
				groups.append(group)
	groups.sort()
	build_panel()

func is_loop(event_id: String) -> bool:
	return event_id.ends_with("_loop") or event_id == "mechanisms/fragile_floor/warning"

func variant_number(event_id: String) -> int:
	return choices.get(event_id, 1)

func choose(event_id: String, variant: int) -> void:
	if not catalog.has(event_id) or variant < 1 or variant > catalog[event_id].size():
		return
	if variant == variant_number(event_id):
		return
	choices[event_id] = variant
	for source in loops.keys():
		if loops[source].has(event_id):
			set_loop(event_id, source, false)
			set_loop(event_id, source, true)

func stream_for(event_id: String, variant: int = 0) -> AudioStream:
	if not catalog.has(event_id):
		return null
	var index := (variant if variant > 0 else variant_number(event_id)) - 1
	if index >= catalog[event_id].size():
		return null
	var file: String = catalog[event_id][index]
	var path := ASSET_ROOT.path_join(event_id).path_join(file)
	if not streams.has(path):
		var stream := load(path) as AudioStream
		if stream and is_loop(event_id):
			stream = stream.duplicate()
			if stream is AudioStreamWAV:
				stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
				stream.loop_end = roundi(stream.get_length() * stream.mix_rate)
			elif stream is AudioStreamOggVorbis:
				stream.loop = true
		streams[path] = stream
	return streams[path]

func report(event_id: String, previewing: bool) -> void:
	var number := variant_number(event_id)
	if not previewing:
		live_label.text = "实机  %s · %d" % [event_id, number]
	clip_played.emit(event_id, number, previewing)

func spatial_player(source: Node2D, stream: AudioStream, db: float) -> AudioStreamPlayer2D:
	var voice := AudioStreamPlayer2D.new()
	voice.process_mode = Node.PROCESS_MODE_PAUSABLE
	voice.stream = stream
	voice.volume_db = db
	voice.max_distance = 900.0
	voice.attenuation = 0.7
	add_child(voice)
	voice.global_position = source.global_position
	return voice

func play(event_id: String, source: Node2D = null, replace_transition := false, gain_db := 0.0) -> void:
	var stream := stream_for(event_id)
	if not stream:
		return
	var db := SHOT_DB + gain_db
	if source:
		if replace_transition:
			var previous = transition_voices.get(source)
			if is_instance_valid(previous):
				previous.stop()
				previous.queue_free()
		var voice := spatial_player(source, stream, db)
		if replace_transition:
			transition_voices[source] = voice
		voice.finished.connect(_finish_voice.bind(source, voice))
		voice.play()
	else:
		var voice := AudioStreamPlayer.new()
		voice.process_mode = Node.PROCESS_MODE_PAUSABLE
		voice.stream = stream
		voice.volume_db = db
		add_child(voice)
		voice.finished.connect(voice.queue_free)
		voice.play()
	report(event_id, false)

func _finish_voice(source: Node2D, voice: AudioStreamPlayer2D) -> void:
	if transition_voices.get(source) == voice:
		transition_voices.erase(source)
	voice.queue_free()

func set_loop(event_id: String, source: Node2D, enabled: bool) -> void:
	var entries: Dictionary = loops.get(source, {})
	if not enabled:
		if entries.has(event_id):
			var voice: AudioStreamPlayer2D = entries[event_id]
			voice.stop()
			voice.queue_free()
			entries.erase(event_id)
			if entries.is_empty():
				loops.erase(source)
		return
	if entries.has(event_id):
		entries[event_id].global_position = source.global_position
		return
	var stream := stream_for(event_id)
	if not stream:
		return
	var voice := spatial_player(source, stream, LOOP_DB)
	entries[event_id] = voice
	loops[source] = entries
	voice.play()
	report(event_id, false)

func clear_loops() -> void:
	for entries: Dictionary in loops.values():
		for voice: AudioStreamPlayer2D in entries.values():
			voice.stop()
			voice.queue_free()
	loops.clear()

func stop_all() -> void:
	clear_loops()
	transition_voices.clear()
	for child in get_children():
		if child is AudioStreamPlayer or child is AudioStreamPlayer2D:
			child.stop()
			if child != preview_player:
				child.queue_free()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_M:
		toggle_panel()
		get_viewport().set_input_as_handled()

func toggle_panel() -> void:
	panel.visible = not panel.visible
	if not panel.visible:
		preview_player.stop()

func build_panel() -> void:
	var ui := CanvasLayer.new()
	ui.layer = 12
	add_child(ui)
	var toggle := Button.new()
	toggle.text = "音效面板 [M]"
	toggle.focus_mode = Control.FOCUS_NONE
	ui.add_child(toggle)
	toggle.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	toggle.offset_left = -146
	toggle.offset_right = -16
	toggle.offset_top = 12
	toggle.pressed.connect(toggle_panel)

	panel = PanelContainer.new()
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.075, 0.098, 0.13, 0.98)
	panel_style.border_color = Color("#5a6881")
	panel_style.set_border_width_all(1)
	panel.add_theme_stylebox_override("panel", panel_style)
	ui.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	panel.offset_left = -382
	panel.offset_right = -16
	panel.offset_top = 53
	var margin := MarginContainer.new()
	for edge in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + edge, 12)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 7)
	margin.add_child(column)
	group_picker = picker(column)
	event_picker = picker(column)
	variant_picker = picker(column)
	for group in groups:
		group_picker.add_item(group)
	var buttons := HBoxContainer.new()
	column.add_child(buttons)
	var preview_button := Button.new()
	preview_button.text = "试听"
	preview_button.focus_mode = Control.FOCUS_NONE
	buttons.add_child(preview_button)
	var stop_button := Button.new()
	stop_button.text = "停止试听"
	stop_button.focus_mode = Control.FOCUS_NONE
	buttons.add_child(stop_button)
	description = Label.new()
	description.text = "选择后，同一事件下次实机触发即使用该音效。"
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(description)
	live_label = Label.new()
	live_label.text = "等待实机触发"
	live_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	column.add_child(live_label)
	preview_player = AudioStreamPlayer.new()
	add_child(preview_player)
	preview_button.pressed.connect(preview)
	stop_button.pressed.connect(preview_player.stop)
	group_picker.item_selected.connect(load_events)
	event_picker.item_selected.connect(load_variants)
	variant_picker.item_selected.connect(func(index: int): choose(selected_event(), index + 1))
	if not groups.is_empty():
		load_events(0)
	panel.hide()

func picker(parent: Control) -> OptionButton:
	var control := OptionButton.new()
	control.focus_mode = Control.FOCUS_NONE
	control.fit_to_longest_item = false
	control.custom_minimum_size.x = 336
	parent.add_child(control)
	return control

func selected_event() -> String:
	if group_picker.selected < 0 or event_picker.selected < 0:
		return ""
	return groups[group_picker.selected].path_join(event_picker.get_item_text(event_picker.selected))

func load_events(index: int) -> void:
	event_picker.clear()
	var prefix := groups[index] + "/"
	var events := catalog.keys()
	events.sort()
	for event_id: String in events:
		if event_id.begins_with(prefix):
			event_picker.add_item(event_id.trim_prefix(prefix))
	event_picker.select(0)
	load_variants(0)

func load_variants(_index: int) -> void:
	var event_id := selected_event()
	variant_picker.clear()
	var surfaces: Array = SURFACE_LABELS.get(event_id, [])
	for file: String in catalog.get(event_id, []):
		var index := variant_picker.item_count
		var label := file.get_basename()
		if index < surfaces.size():
			label += " · " + str(surfaces[index])
		variant_picker.add_item(label)
	if variant_picker.item_count:
		variant_picker.select(variant_number(event_id) - 1)

func preview() -> void:
	var event_id := selected_event()
	var stream := stream_for(event_id)
	if stream:
		preview_player.stream = stream
		preview_player.volume_db = LOOP_DB if is_loop(event_id) else SHOT_DB
		preview_player.play()
		report(event_id, true)
