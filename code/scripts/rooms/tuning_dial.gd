extends "res://scripts/rooms/station.gd"

## 每格是一个独立触点。旋出档位时立即断开原触点。
@export var contacts := PackedStringArray(["neutral", "low", "high"])
@export var paired: StringName
@export var face_art: SpriteFrames = preload("res://assets/art/mechanisms/tuning_dial_lab.tres")
var notch := 0

func _ready() -> void:
	$Mark.hide()
	$Label.hide()
	skin = MechanismArt.attach(self, "tuning_dial", $Mark.position, face_art)

func engage(room, actor: Node2D, _value: bool) -> void:
	if actor.global_position.distance_to(global_position) > reach or (required_flag and not room.input_on(required_flag)):
		return
	notch = (notch + 1) % 3
	room.tell("%s · %d 档" % [caption, notch])

func evaluate(room) -> void:
	for i in contacts.size():
		room.write_flag(contacts[i], i == notch, false)
	skin.show_state("matched" if room.input_on(paired) else "notch_%d" % notch, "step")

func restore() -> void:
	notch = 0
