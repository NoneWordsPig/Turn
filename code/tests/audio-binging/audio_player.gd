extends "res://scripts/player.gd"

signal action_sound(event_id: String, gain_db: float)

const AudioCrate = preload("res://tests/audio-binging/audio_crate.gd")
const RUN_STRIDE := 53.0
const CROUCH_STRIDE := 44.0
const CROUCH_STEP_GAIN_DB := -6.0
const FIRST_STEP := 9.0
const BUTTON_TAP_SECONDS := 5.0 / 24.0
const BUTTON_REACH_OFFSET := 14.0
const BUTTON_APPROACH_SPEED := 270.0

var step_progress := 0.0
var moving_on_ground := false
var mute_landing := true
var dash_hit_body: Object
var pressed_button: Node2D
var press_left := 0.0
var press_x := 0.0
var held_crate: AudioCrate
var contact_crate: AudioCrate
var crate_direction := 0.0
var crate_moved := false
var crate_action := ""

func reset_motion() -> void:
	super.reset_motion()
	step_progress = 0.0
	moving_on_ground = false
	mute_landing = true
	dash_hit_body = null
	pressed_button = null
	press_left = 0.0
	held_crate = null
	contact_crate = null
	crate_action = ""
	art.clear_action()

func begin_button_press(button: Node2D) -> bool:
	if pressed_button or held_crate or not can_use_hands():
		return false
	face_device(button)
	pressed_button = button
	press_x = button.global_position.x - facing * BUTTON_REACH_OFFSET
	press_left = BUTTON_TAP_SECONDS
	art.play_action(&"press_tap")
	return true

func animate_handle(device: Node2D, travel_x: float) -> void:
	if pressed_button or held_crate or not can_use_hands():
		return
	face_device(device)
	art.play_action(&"push_once" if facing * travel_x > 0.0 else &"pull_once")

func face_device(device: Node2D) -> void:
	var dx := device.global_position.x - global_position.x
	if absf(dx) > 2.0:
		facing = signf(dx)

func can_use_hands() -> bool:
	return (controlled and is_on_floor() and not crouched and dash_time <= 0.0
		and not queued_jump and not queued_dash and not Input.is_action_just_pressed("jump")
		and not Input.is_action_just_pressed("dash") and not Input.is_action_pressed("crouch"))

func update_held_crate() -> void:
	if pressed_button or not Input.is_action_pressed("interact") or not can_use_hands():
		held_crate = null
		return
	if held_crate and held_crate.can_grip(self):
		return
	held_crate = null
	for candidate in get_tree().get_nodes_in_group("crates"):
		if candidate is AudioCrate and candidate.can_grip(self):
			held_crate = candidate
			return

func horizontal_input() -> float:
	return 0.0 if pressed_button or held_crate else super.horizontal_input()

func note_crate_action(crate: AudioCrate, direction: float, moved: bool) -> void:
	contact_crate = crate
	crate_direction = direction
	crate_moved = moved

func update_crate_action() -> void:
	if contact_crate and is_on_floor() and not crouched and controlled:
		facing = signf(contact_crate.global_position.x - global_position.x)
		var action := "push" if crate_direction * facing >= 0.0 else "pull"
		if crate_direction == 0.0 and not crate_action.is_empty():
			action = crate_action
		var start := StringName(action + "_start")
		if crate_action != action:
			crate_action = action
			art.play_action(start)
		elif art.animation != start or not art.is_playing():
			var clip := StringName(action + ("_loop" if crate_moved else "_hold"))
			if art.animation != clip:
				art.play_action(clip)
	elif not crate_action.is_empty():
		if can_use_hands() and not pressed_button:
			art.play_action(StringName(crate_action + "_end"))
		crate_action = ""

func _physics_process(delta: float) -> void:
	if finished or awaiting_control:
		return
	dash_hit_body = null
	var grounded := is_on_floor()
	var old_x := position.x
	var was_dashing := dash_time > 0.0
	if pressed_button and not can_use_hands():
		pressed_button = null
		art.clear_action()
	update_held_crate()
	contact_crate = null
	if pressed_button or held_crate:
		velocity.x = 0.0
	super._physics_process(delta)
	var aligning_button := pressed_button != null
	if pressed_button:
		var dx := clampf(press_x - global_position.x, -BUTTON_APPROACH_SPEED * delta, BUTTON_APPROACH_SPEED * delta)
		move_and_collide(Vector2(dx, 0.0))
		press_left -= delta
		if press_left <= 0.0:
			pressed_button = null
	elif held_crate and is_on_floor():
		held_crate.move_gripped(self, super.horizontal_input(), delta)
	update_crate_action()
	if dash_started:
		action_sound.emit("character/dashing/start", 0.0)
	if (was_dashing or dash_started) and dash_time <= 0.0:
		if is_on_wall():
			for index in get_slide_collision_count():
				var collision := get_slide_collision(index)
				if absf(collision.get_normal().x) > 0.9:
					dash_hit_body = collision.get_collider()
					break
		action_sound.emit("character/dashing/wall_hit" if is_on_wall() else "character/dashing/recover", 0.0)
	if not grounded and is_on_floor() and not mute_landing:
		action_sound.emit("character/jumping/land", 0.0)
	if jump_started:
		action_sound.emit("character/jumping/takeoff", 0.0)
	if is_on_floor() or jump_started:
		mute_landing = false
	var direction := Input.get_axis("left", "right") if controlled else 0.0
	var grounded_run := grounded and is_on_floor() and not (was_dashing or dash_started or jump_started)
	var distance := absf(position.x - old_x)
	var stepping := grounded_run and direction != 0.0 and distance > 0.3 and not (contact_crate or aligning_button)
	if stepping:
		var stride := CROUCH_STRIDE if crouched else RUN_STRIDE
		if not moving_on_ground:
			step_progress = 1.0 - FIRST_STEP / stride
		step_progress += distance / stride
		if step_progress >= 1.0:
			action_sound.emit("character/running/footstep", CROUCH_STEP_GAIN_DB if crouched else 0.0)
			step_progress -= 1.0
	moving_on_ground = stepping
