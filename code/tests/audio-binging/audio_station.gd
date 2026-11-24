extends "res://scripts/rooms/station.gd"

const BUTTON_PRESS_SECONDS := 3.0 / 24.0

@export var momentary_button := false
var button_press_revision := -1

func use(room) -> void:
	var before: bool = room.flag_on(flag)
	super.use(room)
	var after: bool = room.flag_on(flag)
	if kind == 1 and before != after:
		room.sound("mechanisms/lever/switch_on" if after else "mechanisms/lever/switch_off", self, true)
	elif kind == 2 and not before:
		if after and momentary_button:
			room.sound("mechanisms/button/press", self, true)
			var revision: int = room.audio_revision
			button_press_revision = revision
			await get_tree().create_timer(BUTTON_PRESS_SECONDS, false, true).timeout
			if revision == room.audio_revision:
				button_press_revision = -1
				room.sound("mechanisms/button/release", self, true)
		elif after:
			room.sound("mechanisms/key/collect", self)
		elif room.notice == "顺序不符":
			room.sound("mechanisms/collector/wrong_order", self)
