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

var controlled := false:
	set(value):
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
var figure_row := -1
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
	$Figure.scale.y = 1.1 * height / standing_size.y

func can_stand() -> bool:
	# 只检查头顶将要占据的空间，脚下的平台不参与判定。
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = headroom
	query.transform = global_transform.translated_local(Vector2(0, -CROUCH_HEIGHT / 2.0))
	query.collision_mask = collision_mask
	query.exclude = [get_rid()]
	return get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()

func _process(delta: float) -> void:
	var running := absf(velocity.x) > 12.0 and is_on_floor() and not crouching
	var row := (2 if collision_mask == 2 else 0) + int(running)
	if row != figure_row:
		figure_row = row
		figure_clock = 0.0
	elif not finished:
		figure_clock = fmod(figure_clock + delta * (run_animation_fps if running else 5.0), 8.0)
	$Figure.frame = row * 8 + int(figure_clock)
	$Figure.scale.x = facing * 1.1

func reset_motion() -> void:
	set_crouching(false)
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
	buffer = maxf(0, buffer - delta)
	grace = coyote_time if can_jump else maxf(0, grace - delta)
	var direction := Input.get_axis("left", "right") if controlled else 0.0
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
		move_and_slide()
		if is_on_wall():
			dash_time = 0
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
		velocity.y = -jump_speed
		grace = 0
		buffer = 0
		steering_jump = true
		paused_jump_hold = 0.0
		paused_jump_released = false
	else:
		# 按住 Z 时在跳顶短暂减轻重力，给玩家微调落点的时间。
		var near_apex := steering_jump and absf(velocity.y) < jump_speed * 0.15
		velocity.y += gravity * (0.65 if near_apex else 1.0) * delta
	if steering_jump and (paused_jump_released or not Input.is_action_pressed("jump")):
		# 停顿只影响松键截断，不会额外推进角色或增加原有上升速度。
		var release_speed := jump_speed * jump_release_ratio + gravity * paused_jump_hold
		velocity.y = maxf(velocity.y, -release_speed)
		steering_jump = false
	if velocity.y >= jump_speed * 0.15:
		steering_jump = false
	move_and_slide()
	if controlled and direction:
		for index in get_slide_collision_count():
			var hit := get_slide_collision(index)
			if absf(hit.get_normal().x) > 0.9 and hit.get_collider().has_method("push"):
				hit.get_collider().push(self, direction, delta)
	can_jump = is_on_floor()
	if can_jump:
		charged = true
		steering_jump = false
	elif is_on_ceiling():
		steering_jump = false
