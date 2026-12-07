extends "res://scripts/rooms/station.gd"

@export_range(1, 30, 0.5) var seconds := 8.0
@export var face_art: SpriteFrames = preload("res://assets/art/mechanisms/timed_switch_lab.tres")
var remaining := 0.0
var started := false

func _ready() -> void:
	$Mark.hide()
	$Label.hide()
	skin = MechanismArt.attach(self, "timed_switch", $Mark.position, face_art)

func engage(room, actor: Node2D, _value: bool) -> void:
	if actor.global_position.distance_to(global_position) <= reach and (not required_flag or room.input_on(required_flag)):
		started = true
		remaining = seconds
		room.write_flag(flag, true, false)
		skin.show_state("countdown", "trigger")

func _physics_process(delta: float) -> void:
	remaining = maxf(0, remaining - delta)

func evaluate(room) -> void:
	room.write_flag(flag, remaining > 0, false)
	if remaining <= 0:
		skin.show_state("expired" if started else "ready")
	elif skin.animation != &"trigger" or not skin.is_playing():
		skin.animation = &"countdown"
		skin.pause()
		skin.frame = clampi(floori(6 * (1.0 - remaining / seconds)), 0, 5)

func restore() -> void:
	remaining = 0.0
	started = false
