extends CharacterBody2D

const DashCamera = preload("res://scripts/dash_camera.gd")

@export_group("Run")
@export_range(60, 600) var run_speed := 200.0
## 从静止到全速的时间（秒）。地面松键和反向会更快地减速。
@export_range(0.02, 0.25, 0.01) var run_up_time := 0.08
## 空中水平加速度相对地面的比例。
@export_range(0.1, 1.0, 0.05) var air_control := 0.7
@export_range(40, 180) var crouch_speed := 80.0
## 跑步循环的播放帧率。待机动画单独计时。
@export_range(1.0, 24.0, 0.5) var run_animation_fps := 10.0
@export_group("Jump")
@export_range(100, 750) var jump_speed := 470.0
@export_range(400, 2000) var gravity := 1250.0
## 提前松开跳跃键时，保留的最大上升速度占起跳速度的比例。
@export_range(0.2, 1.0, 0.05) var jump_release_ratio := 0.45
@export_range(0.0, 0.2, 0.01) var coyote_time := 0.08
@export_range(0.0, 0.2, 0.01) var jump_buffer_time := 0.10
@export_group("Dash")
@export_range(300, 1000) var dash_speed := 530.0
@export_range(0.05, 0.35) var dash_duration := 0.15
## 冲刺时镜头轻震的幅度（像素）。设为 0 可关闭。
@export_range(0.0, 5.0, 0.5) var dash_shake_pixels := 2.0

var gravity_fields := {}

func local_gravity() -> float:
	var scale_factor := 1.0
	for factor in gravity_fields.values():
		scale_factor = minf(scale_factor, factor)
	return gravity * scale_factor

var controlled := false:
	set(value):
		if controlled and not value and is_node_ready():
			$Sounds.reset_stride()
		controlled = value
		if not value:
			buffer = 0.0
			steering_jump = false
			queued_jump = false
			queued_dash = false
var finished := false
var can_jump := false
var dash_direction := 1.0
var facing := 1.0
var dash_time := 0.0
var charged := true
var grace := 0.0
var buffer := 0.0
var steering_jump := false
var paused_jump_hold := 0.0
var paused_jump_released := false
var queued_jump := false
var queued_dash := false

const CROUCH_HEIGHT := 22.0
var crouching := false
var figure_clock := 0.0
enum Motion { IDLE, RUN, CROUCH_IN, CROUCH_IDLE, CROUCH_WALK, CROUCH_OUT, PUSH_IN, PUSH_LOOP, PUSH_HOLD, PUSH_OUT, RISE, APEX, FALL, DASH, CROUCH_START, CROUCH_STOP, PUSH_ONCE, PULL_ONCE, PRESS, CLIMB }
const FRAME_COUNTS := [8, 8, 4, 4, 6, 4, 3, 6, 2, 3, 4, 3, 9, 5, 2, 2, 6, 6, 5, 4]
const FRAME_RATES := [5, 18, 24, 6, 12, 24, 24, 14, 6, 24, 24, 24, 12, 50, 24, 24, 24, 24, 24, 8]
var last_climb_tick := -2
var hand_motion := Motion.IDLE
var hand_frame := 0.0
var hand_contact := Callable()
var hand_stance_x := 0.0
var figure_row := Motion.IDLE
var push_contact := 0.0
var crate_moving := false
@onready var collider: CollisionShape2D = $CollisionShape2D
@onready var standing_size: Vector2 = collider.shape.size

var headroom := RectangleShape2D.new()

func _ready() -> void:
	headroom.size = Vector2(standing_size.x - 0.1, standing_size.y - CROUCH_HEIGHT - 0.1)

func set_crouching(value: bool) -> void:
	if crouching == value:
		return
	crouching = value
	var height := CROUCH_HEIGHT if value else standing_size.y
	collider.shape.size.y = height
	collider.position.y = (standing_size.y - height) / 2.0
	_set_motion(Motion.CROUCH_IN if value else Motion.CROUCH_OUT)

func can_stand() -> bool:
	# 只检查头顶将要占据的空间，脚下的平台不参与判定。
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = headroom
	query.transform = global_transform.translated_local(Vector2(0, -CROUCH_HEIGHT / 2.0))
	query.collision_mask = collision_mask
	query.exclude = [get_rid()]
	return get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()

func _set_motion(row: Motion) -> void:
	if figure_row != row:
		figure_row = row
		figure_clock = 0.0

## handle_direction is the direction the lever moves in world space, or zero for a button.
func operate_handle(handle_x: float, handle_direction: int, contact: Callable) -> void:
	if hand_motion != Motion.IDLE or finished or not controlled:
		return
	if absf(handle_x - global_position.x) > 1.0:
		facing = signf(handle_x - global_position.x)
	hand_stance_x = handle_x - facing * 13.0
	dash_time = 0.0
	buffer = 0.0
	push_contact = 0.0
	hand_motion = Motion.PRESS if handle_direction == 0 else (Motion.PUSH_ONCE if handle_direction == facing else Motion.PULL_ONCE)
	hand_frame = 0.0
	hand_contact = contact
	_set_motion(hand_motion)

func end_hand_action() -> void:
	hand_motion = Motion.IDLE
	hand_contact = Callable()

func advance_hand_action(delta: float) -> void:
	hand_frame += delta * float(FRAME_RATES[hand_motion])
	var contact_frame := 2 if hand_motion == Motion.PRESS else 3
	if hand_frame >= contact_frame and hand_contact.is_valid():
		var commit := hand_contact
		hand_contact = Callable()
		commit.call()
	if hand_frame >= float(FRAME_COUNTS[hand_motion]):
		end_hand_action()

func _motion() -> Motion:
	var playing := figure_clock < float(FRAME_COUNTS[figure_row])
	if dash_time > 0:
		return Motion.DASH
	if controlled and Engine.get_physics_frames() - last_climb_tick <= 1:
		return Motion.CLIMB
	if crouching:
		if figure_row == Motion.CROUCH_IN and playing:
			return Motion.CROUCH_IN
		if absf(velocity.x) > 8:
			if figure_row not in [Motion.CROUCH_START, Motion.CROUCH_WALK] or (figure_row == Motion.CROUCH_START and playing):
				return Motion.CROUCH_START
			return Motion.CROUCH_WALK
		if figure_row == Motion.CROUCH_WALK or (figure_row == Motion.CROUCH_STOP and playing):
			return Motion.CROUCH_STOP
		return Motion.CROUCH_IDLE
	if figure_row == Motion.CROUCH_OUT and playing:
		return Motion.CROUCH_OUT
	if not is_on_floor():
		if absf(velocity.y) < 55:
			return Motion.APEX
		return Motion.RISE if velocity.y < 0 else Motion.FALL
	if push_contact > 0:
		if figure_row not in [Motion.PUSH_IN, Motion.PUSH_LOOP, Motion.PUSH_HOLD]:
			return Motion.PUSH_IN
		if figure_row == Motion.PUSH_IN and playing:
			return Motion.PUSH_IN
		return Motion.PUSH_LOOP if crate_moving else Motion.PUSH_HOLD
	if figure_row in [Motion.PUSH_IN, Motion.PUSH_LOOP, Motion.PUSH_HOLD] or (figure_row == Motion.PUSH_OUT and playing):
		return Motion.PUSH_OUT
	return Motion.RUN if absf(velocity.x) > 12 else Motion.IDLE

func _process(delta: float) -> void:
	if hand_motion != Motion.IDLE:
		_set_motion(hand_motion)
		figure_clock = hand_frame
	elif not finished:
		_set_motion(_motion())
		var rate := run_animation_fps if figure_row == Motion.RUN else float(FRAME_RATES[figure_row])
		if figure_row != Motion.CLIMB or absf(get_real_velocity().y) > 1.0:
			figure_clock += delta * rate
	var count := int(FRAME_COUNTS[figure_row])
	var one_shot := hand_motion != Motion.IDLE or figure_row in [Motion.CROUCH_IN, Motion.CROUCH_OUT, Motion.PUSH_IN, Motion.PUSH_OUT, Motion.RISE, Motion.APEX, Motion.DASH, Motion.CROUCH_START, Motion.CROUCH_STOP]
	var frame_index := mini(int(figure_clock), count - 1) if one_shot else int(figure_clock) % count
	if figure_row == Motion.FALL:
		var band := int(velocity.y > jump_speed * 0.45) + int(velocity.y > jump_speed * 0.90)
		frame_index = band * 3 + int(figure_clock) % 3
	var row := figure_row + (FRAME_COUNTS.size() if collision_mask == 2 else 0)
	$Figure.frame_coords = Vector2i(frame_index, row)
	$Figure.scale.x = facing * 1.1

func reset_motion() -> void:
	last_climb_tick = -2
	end_hand_action()
	$Sounds.reset_stride()
	set_crouching(false)
	push_contact = 0
	_set_motion(Motion.IDLE)
	velocity = Vector2.ZERO
	dash_time = 0
	$Trail.clear()
	grace = 0
	buffer = 0
	steering_jump = false
	paused_jump_hold = 0.0
	paused_jump_released = false
	can_jump = false
	charged = true
	queued_jump = false
	queued_dash = false

func launch_from_spring(speed: float) -> void:
	velocity.y = -speed
	steering_jump = false
	can_jump = false
	grace = 0.0
	buffer = 0.0

func sample_room_transition_input(upward_pause_delta := 0.0) -> void:
	queued_jump = queued_jump or Input.is_action_just_pressed("jump")
	queued_dash = queued_dash or Input.is_action_just_pressed("dash")
	if upward_pause_delta > 0.0 and steering_jump and velocity.y < 0.0 and not paused_jump_released:
		if Input.is_action_just_released("jump") or not Input.is_action_pressed("jump"):
			paused_jump_released = true
		else:
			paused_jump_hold += upward_pause_delta

func _physics_process(delta: float) -> void:
	if finished:
		return
	if hand_motion != Motion.IDLE:
		velocity.x = 0
		if hand_contact.is_valid() and is_on_floor():
			var step_x := clampf(hand_stance_x - global_position.x, -run_speed * delta, run_speed * delta)
			if test_move(global_transform.translated(Vector2(step_x, 0)), Vector2.DOWN * 2):
				velocity.x = step_x / delta
		velocity.y += local_gravity() * delta
		move_with_contacts()
		can_jump = is_on_floor()
		advance_hand_action(delta)
		return
	var started_on_floor := is_on_floor()
	var before_x := global_position.x
	var falling := velocity.y
	buffer = maxf(0, buffer - delta)
	grace = coyote_time if can_jump else maxf(0, grace - delta)
	var direction := Input.get_axis("left", "right") if controlled else 0.0
	push_contact = maxf(0, push_contact - delta) if direction * facing > 0 else 0.0
	if direction and dash_time <= 0:
		facing = signf(direction)
	if controlled and dash_time <= 0:
		if Input.is_action_pressed("crouch") and is_on_floor():
			set_crouching(true)
			buffer = 0.0
		elif crouching and not Input.is_action_pressed("crouch") and can_stand():
			set_crouching(false)
	var jump_pressed := controlled and not crouching and (queued_jump or Input.is_action_just_pressed("jump"))
	var dash_pressed := controlled and not crouching and (queued_dash or Input.is_action_just_pressed("dash"))
	queued_jump = false
	queued_dash = false
	if jump_pressed:
		buffer = jump_buffer_time
	if charged and dash_pressed:
		dash_direction = facing
		$Sounds.cue("dash")
		dash_time = dash_duration
		charged = false
		grace = 0
		buffer = 0
		can_jump = false
		steering_jump = false
		var camera := get_viewport().get_camera_2d() as DashCamera
		if camera:
			camera.play_dash_shake(dash_direction * dash_shake_pixels)
	if dash_time > 0:
		velocity = Vector2(dash_direction * dash_speed, 0)
		dash_time -= delta
		$Trail.stamp($Figure)
		move_with_contacts(dash_direction)
		if is_on_wall():
			$Sounds.cue("wall")
			dash_time = 0
		elif dash_time <= 0:
			$Sounds.cue("recover")
		return
	if controlled:
		var acceleration := run_speed / run_up_time
		if direction == 0.0 or direction * velocity.x < 0.0:
			acceleration *= 1.6
		if not is_on_floor():
			acceleration *= air_control
		velocity.x = move_toward(velocity.x, direction * (crouch_speed if crouching else run_speed), acceleration * delta)
	elif is_on_floor():
		velocity.x = 0.0
	if controlled and (can_jump or grace > 0) and (jump_pressed or buffer > 0):
		$Sounds.cue("jump")
		velocity.y = -jump_speed
		grace = 0
		buffer = 0
		steering_jump = true
		paused_jump_hold = 0.0
		paused_jump_released = false
	else:
		# 按住 Z 时在跳顶短暂减轻重力，给玩家微调落点的时间。
		var near_apex := steering_jump and absf(velocity.y) < jump_speed * 0.15
		velocity.y += local_gravity() * (0.65 if near_apex else 1.0) * delta
	if steering_jump and (paused_jump_released or not Input.is_action_pressed("jump")):
		# 停顿只影响松键截断，不会额外推进角色或增加原有上升速度。
		var release_speed := jump_speed * jump_release_ratio + gravity * paused_jump_hold
		velocity.y = maxf(velocity.y, -release_speed)
		steering_jump = false
	if velocity.y >= jump_speed * 0.15:
		steering_jump = false
	move_with_contacts()
	if controlled and direction:
		for index in get_slide_collision_count():
			var hit := get_slide_collision(index)
			if hit.get_normal().x * signf(direction) < -0.9 and hit.get_collider().has_method("push"):
				var moved: float = hit.get_collider().push(self, direction, delta)
				crate_moving = absf(moved) > 0.01
				push_contact = 0.09
				if crate_moving:
					move_and_collide(Vector2(moved, 0))
					velocity.x = moved / delta
				break
	can_jump = is_on_floor()
	if controlled:
		$Sounds.ground_motion(absf(global_position.x - before_x), can_jump, crouching, push_contact > 0, crate_moving)
		if can_jump and not started_on_floor and falling > 100:
			$Sounds.cue("land")
	if can_jump:
		charged = true
		steering_jump = false
	elif is_on_ceiling():
		steering_jump = false

func move_with_contacts(dash_sign := 0.0) -> void:
	move_and_slide()
	for index in get_slide_collision_count():
		var hit := get_slide_collision(index)
		var body := hit.get_collider()
		if body and body.has_method("actor_contact"):
			body.actor_contact(hit.get_normal(), dash_sign)
