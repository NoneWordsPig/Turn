extends "res://scripts/player.gd"

signal action_sound(event_id: String)

var step_distance := 0.0
var was_running := false
var mute_landing := true
var dash_hit_body: Object

func reset_motion() -> void:
	super.reset_motion()
	step_distance = 0.0
	was_running = false
	mute_landing = true
	dash_hit_body = null

func _physics_process(delta: float) -> void:
	if finished or awaiting_control:
		return
	dash_hit_body = null
	var grounded := is_on_floor()
	var old_x := position.x
	var was_dashing := dash_time > 0.0
	super._physics_process(delta)
	if dash_started:
		action_sound.emit("character/dashing/start")
	if (was_dashing or dash_started) and dash_time <= 0.0:
		if is_on_wall():
			for index in get_slide_collision_count():
				var collision := get_slide_collision(index)
				if absf(collision.get_normal().x) > 0.9:
					dash_hit_body = collision.get_collider()
					break
		action_sound.emit("character/dashing/wall_hit" if is_on_wall() else "character/dashing/recover")
	if not grounded and is_on_floor() and not mute_landing:
		action_sound.emit("character/jumping/land")
	if jump_started:
		action_sound.emit("character/jumping/takeoff")
	if is_on_floor() or jump_started:
		mute_landing = false
	var direction := Input.get_axis("left", "right") if controlled else 0.0
	var grounded_run := grounded and is_on_floor() and not (was_dashing or dash_started or jump_started)
	var distance := absf(position.x - old_x)
	var running := grounded_run and direction != 0.0 and distance > 0.3
	if running:
		step_distance += distance
		if not was_running or step_distance >= 49.0:
			action_sound.emit("character/running/footstep")
			step_distance = 0.0
	was_running = running
