extends Node2D
const MechanismArt = preload("res://scripts/rooms/mechanism_art.gd")
var skin: MechanismArt

@export_enum("出口", "拉杆", "印记/拾取物", "日志", "终点", "一次按钮") var kind := 0
@export var mark_texture: Texture2D
@export var button_art: SpriteFrames
@export var pickup_art: SpriteFrames
## 停靠后才能看见、拔走后随身携带的单件货物。
@export var show_only_when_available := false
@export var caption := "出口"
@export var flag: StringName
@export var required_flag: StringName
@export var locked_message := "联锁尚未解除"
@export var level_wide := false
@export_storage var reset_on_death := false
@export var reach := 48.0
@export_multiline var body := ""
@export var note_stamp := ""
@export var additional_record_flag: StringName
@export var pickup_hint := ""
@export var pause_reading := true

func _ready() -> void:
	$Label.text = caption
	$Label.hide()
	if kind == 3 and body.strip_edges().is_empty():
		$Mark.hide()
	if mark_texture and $Mark is Sprite2D:
		$Mark.texture = mark_texture
	if kind == 2 and pickup_art:
		skin = MechanismArt.attach(self, "key", $Mark.position, pickup_art)
		$Mark.hide()
	elif kind == 1:
		skin = MechanismArt.attach(self, "lever", Vector2(0, -16))
		$Mark.hide()
	elif kind == 5:
		skin = MechanismArt.attach(self, "button", $Mark.position, button_art)
		$Mark.hide()

func can_use() -> bool:
	return kind != 3 or not body.strip_edges().is_empty()

func evaluate(room) -> void:
	if kind in [2, 5]:
		var taken: bool = room.flag_on(flag)
		if kind == 2 and show_only_when_available:
			var ready_to_take: bool = not taken and (not required_flag or room.input_on(required_flag))
			if skin:
				skin.visible = ready_to_take
			else:
				$Mark.visible = ready_to_take
		if kind == 2 and pickup_art:
			skin.show_state("collected" if taken else "available", "collect" if taken else "")
		if kind == 5:
			skin.show_state("used" if taken else "up", "press" if taken else "release", "button/press" if taken else "button/release")
		$Mark.modulate.a = 0.28 if taken else 1.0
		$Label.text = caption + (" ✓" if taken else "")
	elif kind == 1:
		var on: bool = room.flag_on(flag)
		var action := "switch_on" if on else "switch_off"
		skin.show_state("on" if on else "off", action, "lever/" + action)
		$Label.text = "%s · %s" % [caption, "开" if room.flag_on(flag) else "关"]

func use(room) -> void:
	if required_flag and not room.input_on(required_flag):
		room.tell(locked_message)
		return
	match kind:
		0: room.travel(name)
		1:
			var direction := -1 if room.flag_on(flag) else 1
			room.player.operate_handle(global_position.x - direction * 10, direction, engage.bind(room, room.player, direction == 1))
		2:
			room.write_flag(flag, true, level_wide)
			if room.flag_on(flag):
				if pickup_hint.is_empty():
					room.tell("%s ✓" % caption)
				else:
					room.tell("%s ✓　%s" % [caption, pickup_hint], 5.0)
		3:
			room.write_flag(flag, true, level_wide)
			if additional_record_flag:
				room.write_flag(additional_record_flag, true, level_wide)
			room.read_note(caption, body, pause_reading, note_stamp)
		4:
			room.complete()
		5:
			if not room.flag_on(flag):
				room.player.operate_handle(global_position.x, 0, engage.bind(room, room.player, true))

func engage(room, actor: Node2D, value: bool) -> void:
	if actor.global_position.distance_to(global_position) > reach or (required_flag and not room.input_on(required_flag)):
		return
	room.write_flag(flag, value, level_wide)
	if kind == 5 and room.flag_on(flag):
		room.tell("%s ✓" % caption)
