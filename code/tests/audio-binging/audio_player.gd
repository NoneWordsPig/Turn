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
	if finished:
		return
	dash_hit_body = null
	var grounded := is_on_floor()
	var old_x := position.x
	var old_facing := facing
	var was_dashing := dash_time > 0.0
	var dash_accepted := controlled and charged and (queued_dash or Input.is_action_just_pressed("dash"))
	var jump_pressed := queued_jump or Input.is_action_just_pressed("jump")
	var jump_accepted := controlled and not (was_dashing or dash_accepted) and (can_jump or grace > delta) and (jump_pressed or buffer > delta)
	super._physics_process(delta)
	if dash_accepted:
		action_sound.emit("character/dashing/start")
	if (was_dashing or dash_accepted) and dash_time <= 0.0:
		if is_on_wall():
			for index in get_slide_collision_count():
				var collision := get_slide_collision(index)
				if absf(collision.get_normal().x) > 0.9:
					dash_hit_body = collision.get_collider()
					break
		action_sound.emit("character/dashing/wall_hit" if is_on_wall() else "character/dashing/recover")
	if not grounded and is_on_floor() and not mute_landing:
		action_sound.emit("character/jumping/land")
	if jump_accepted:
		action_sound.emit("character/jumping/takeoff")
	if is_on_floor() or jump_accepted:
		mute_landing = false
	var direction := Input.get_axis("left", "right") if controlled else 0.0
	var grounded_run := grounded and is_on_floor() and not (was_dashing or dash_accepted or jump_accepted)
	if grounded_run and old_facing != facing and direction != 0.0:
		action_sound.emit("character/turning/pivot")
	var distance := absf(position.x - old_x)
	var running := grounded_run and direction != 0.0 and distance > 0.3
	if running:
		step_distance += distance
		if not was_running or step_distance >= 49.0:
			action_sound.emit("character/running/footstep")
			step_distance = 0.0
	elif grounded_run and was_running and controlled and direction == 0.0:
		action_sound.emit("character/running/stop")
	was_running = running
