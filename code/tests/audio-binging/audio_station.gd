extends "res://scripts/rooms/station.gd"

const BUTTON_PRESS_SECONDS := 3.0 / 24.0
const BUTTON_CONTACT_SECONDS := 2.0 / 24.0

@export var momentary_button := false
var button_press_revision := -1
var button_cycle_revision := -1

func use(room) -> void:
	if momentary_button:
		press_button(room)
		return
	var before: bool = room.flag_on(flag)
	super.use(room)
	var after: bool = room.flag_on(flag)
	if kind == 1 and before != after:
		room.player.animate_handle(self, 1.0 if after else -1.0)
		room.sound("mechanisms/lever/switch_on" if after else "mechanisms/lever/switch_off", self, true)
	elif kind == 2 and not before:
		if after:
			room.sound("mechanisms/key/collect", self)
		elif room.notice == "顺序不符":
			room.sound("mechanisms/collector/wrong_order", self)

func press_button(room) -> void:
	var revision: int = room.audio_revision
	var actor = room.player
	if button_cycle_revision == revision or not actor.begin_button_press(self):
		return
	button_cycle_revision = revision
	await get_tree().create_timer(BUTTON_CONTACT_SECONDS, false, true).timeout
	if revision != room.audio_revision:
		return
	if actor != room.player or actor.pressed_button != self:
		button_cycle_revision = -1
		return
	super.use(room)
	button_press_revision = revision
	room.sound("mechanisms/button/press", self, true)
	await get_tree().create_timer(BUTTON_PRESS_SECONDS, false, true).timeout
	if revision != room.audio_revision:
		return
	button_press_revision = -1
	room.sound("mechanisms/button/release", self, true)
	await get_tree().create_timer(BUTTON_PRESS_SECONDS, false, true).timeout
	if revision == room.audio_revision:
		button_cycle_revision = -1
