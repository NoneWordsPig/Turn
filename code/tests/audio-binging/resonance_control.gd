@tool
extends Node2D

@export_enum("定时开关", "调谐轮", "耦合锚点") var kind := 0
@export var caption := "操作"
@export var output: StringName
@export var inputs := PackedStringArray()
@export var reach := 49.0

var time_left := 0.0
var notch := 0
var timer_started := false
var matched_delay := 0.0

func restore() -> void:
	time_left = 0.0
	notch = 0
	timer_started = false
	matched_delay = 0.0
	queue_redraw()

func use(room) -> void:
	match kind:
		0:
			time_left = 6.0
			timer_started = true
			room.write_flag(output, true, false)
			room.sound("mechanisms/timed_switch/trigger", self, true)
		1:
			notch = (notch + 1) % 3
			var matched := notch == 2
			room.write_flag(output, matched, false)
			room.tell("调谐档位 %d%s" % [notch + 1, " · 匹配" if matched else ""])
			room.sound("mechanisms/tuning_dial/step", self, true)
			matched_delay = 4.0 / 20.0 if matched else 0.0
		2:
			for flag in inputs:
				if not room.flag_on(flag):
					room.tell("先把调谐轮拨到匹配档")
					return
			if time_left <= 0.0:
				time_left = 1.8
				room.write_flag(output, false, false)
				room.sound("mechanisms/coupled_anchor/engage", self, true)
	queue_redraw()

func audio_update(room) -> void:
	var delta := get_physics_process_delta_time()
	if kind == 1:
		if matched_delay > 0.0:
			matched_delay = maxf(0.0, matched_delay - delta)
			if is_zero_approx(matched_delay):
				matched_delay = 0.0
				room.sound("mechanisms/tuning_dial/matched", self)
		return
	if time_left > 0.0:
		var tick := ceili(time_left)
		time_left = maxf(0.0, time_left - delta)
		if time_left == 0.0:
			room.write_flag(output, kind == 2, false)
			room.sound("mechanisms/timed_switch/expired" if kind == 0 else "mechanisms/coupled_anchor/settle", self)
		elif kind == 0 and tick != ceili(time_left):
			room.sound("mechanisms/timed_switch/countdown_tick", self)
		queue_redraw()
	if kind == 2:
		room.loop("mechanisms/coupled_anchor/strained_loop", self, time_left > 0.0)

func _draw() -> void:
	var body := Rect2(-17, -20, 34, 36)
	draw_rect(body, Color("#31394b"))
	draw_rect(body, Color("#b69fd2"), false, 2)
	match kind:
		0:
			for index in 6:
				var color := Color("#e5b567") if index < ceili(time_left) else Color("#647283")
				draw_rect(Rect2(-12 + index * 4, -9, 3, 12), color)
		1:
			draw_circle(Vector2(0, -2), 10, Color("#85789c"), false, 2)
			draw_line(Vector2(0, -2), Vector2(0, -11).rotated((notch - 1) * 0.68) + Vector2(0, -2), Color.AQUAMARINE, 3)
		2:
			var beam_color := Color.AQUAMARINE if time_left > 0.0 else Color("#697b98")
			draw_rect(Rect2(-10, -8, 20, 11), beam_color, false, 2)
			draw_line(Vector2(-9, 4), Vector2(9, -8), beam_color, 2)
