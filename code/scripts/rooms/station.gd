extends Node2D
const MechanismArt = preload("res://scripts/rooms/mechanism_art.gd")
var skin: MechanismArt

@export_enum("出口", "拉杆", "钥匙/按钮", "日志", "终点") var kind := 0
@export var caption := "出口"
@export var flag: StringName
@export var required_flag: StringName
@export var level_wide := false
@export var reset_on_death := false
@export var reach := 48.0
@export_multiline var body := ""
@export var pause_reading := true

func _ready() -> void:
	$Label.text = caption
	$Label.hide()
	if kind == 1:
		skin = MechanismArt.attach(self, "lever", Vector2(0, -16))
		$Mark.hide()

func evaluate(room) -> void:
	if kind == 2:
		var taken: bool = room.flag_on(flag)
		$Mark.modulate.a = 0.28 if taken else 1.0
		$Label.text = caption + (" ✓" if taken else "")
	elif kind == 1:
		var on: bool = room.flag_on(flag)
		var action := "switch_on" if on else "switch_off"
		skin.show_state("on" if on else "off", action, "lever/" + action)
		$Label.text = "%s · %s" % [caption, "开" if room.flag_on(flag) else "关"]

func use(room) -> void:
	match kind:
		0: room.travel(name)
		1: room.write_flag(flag, not room.flag_on(flag), level_wide)
		2:
			room.write_flag(flag, true, level_wide)
			if room.flag_on(flag):
				room.tell("%s ✓" % caption)
		3: room.read_note(caption, body, pause_reading)
		4:
			if required_flag and not room.flag_on(required_flag):
				room.tell("终端待联锁 · 检查通行印记和校准光路")
				return
			room.complete()
