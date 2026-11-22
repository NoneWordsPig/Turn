extends PanelContainer

signal closed

const Library = preload("res://tests/art_binding/art_library.gd")
const COMPARE_SKINS := ["scene_live", "scene_lab", "scene_store", "scene_inner"]

@onready var items: OptionButton = %Items
@onready var clips: OptionButton = %Clips
@onready var cards: HBoxContainer = %Cards
@onready var status_line: Label = %StatusLine
@onready var frame_label: Label = %Frame
@onready var play_button: Button = %Play

var library
var part_ids: Array = []
var clip_names: Array[String] = []
var frame_sets: Array[SpriteFrames] = []
var previews: Array[TextureRect] = []
var frame_index := 0
var frame_count := 0
var frame_rate := 12.0
var elapsed := 0.0
var playing := true


func configure(art_library) -> void:
	library = art_library
	for part: String in Library.PART_NAMES:
		part_ids.append(part)
		items.add_item(Library.PART_NAMES[part])
	for skin in COMPARE_SKINS:
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var title := Label.new()
		title.text = Library.SKIN_NAMES[skin]
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		column.add_child(title)
		var preview := TextureRect.new()
		preview.custom_minimum_size = Vector2(0, 200)
		preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
		column.add_child(preview)
		previews.append(preview)
		cards.add_child(column)

	items.item_selected.connect(_select_part)
	clips.item_selected.connect(_select_clip)
	%Close.pressed.connect(func(): closed.emit())
	%Previous.pressed.connect(func(): _step(-1))
	%Next.pressed.connect(func(): _step(1))
	play_button.pressed.connect(func(): _set_playing(not playing))
	items.select(0)
	_select_part(0)


func _select_part(index: int) -> void:
	var part: String = part_ids[index]
	status_line.text = "%s    %s" % [
		part, "素材预览 · 玩法待接入" if part in Library.PREVIEW_ONLY else "可在地图上操作"
	]
	frame_sets.clear()
	clip_names.clear()
	clips.clear()
	for skin in COMPARE_SKINS:
		var frames: SpriteFrames = library.part_frames(part, skin)
		frame_sets.append(frames)
		for clip in frames.get_animation_names():
			if not clip in clip_names:
				clip_names.append(clip)

	clip_names.sort()
	for clip in clip_names:
		clips.add_item(clip)
	if clip_names.is_empty():
		frame_count = 0
		_redraw_frames()
		return
	clips.select(0)
	_select_clip(0)


func _select_clip(index: int) -> void:
	var clip := clip_names[index]
	frame_count = 0
	for frames in frame_sets:
		if frames.has_animation(clip):
			frame_count = maxi(frame_count, frames.get_frame_count(clip))
			frame_rate = frames.get_animation_speed(clip)
	frame_index = 0
	elapsed = 0.0
	_redraw_frames()


func _process(delta: float) -> void:
	if not visible or not playing or frame_count < 2:
		return
	elapsed += delta * frame_rate
	if elapsed >= 1.0:
		var steps := floori(elapsed)
		elapsed -= steps
		frame_index = posmod(frame_index + steps, frame_count)
		_redraw_frames()


func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		closed.emit()


func _set_playing(value: bool) -> void:
	playing = value
	play_button.text = "暂停" if playing else "播放"


func _step(direction: int) -> void:
	if frame_count == 0:
		return
	_set_playing(false)
	frame_index = posmod(frame_index + direction, frame_count)
	_redraw_frames()


func _redraw_frames() -> void:
	frame_label.text = "%d / %d" % [frame_index + 1, frame_count] if frame_count else "—"
	for index in previews.size():
		var image: Texture2D
		if frame_count:
			var frames := frame_sets[index]
			var clip := clip_names[clips.selected]
			if frames.has_animation(clip) and frames.get_frame_count(clip):
				image = frames.get_frame_texture(clip, mini(frame_index, frames.get_frame_count(clip) - 1))
		previews[index].texture = image
