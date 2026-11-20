extends Node2D
@export_enum("出口", "拉杆", "钥匙/按钮", "日志", "终点") var kind := 0
@export var caption := "出口"
@export var flag: StringName
@export var level_wide := false
@export var reset_on_death := false
@export var reach := 48.0
@export_multiline var body := ""
@export var pause_reading := true

func _ready() -> void:
	$Label.text = caption

func evaluate(room) -> void:
	if kind == 2:
		var taken: bool = room.flag_on(flag)
		$Mark.modulate.a = 0.28 if taken else 1.0
		$Label.text = caption + (" ✓" if taken else "")
	elif kind == 1:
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
		4: room.complete()
