extends CharacterBody2D

const DashCamera = preload("res://scripts/dash_camera.gd")
const PlayerArt = preload("res://scripts/player_art.gd")
const CROUCH_HEIGHT := 22.0
const CROUCH_SPEED_RATIO := 0.45

@export_group("Run")
@export_range(60, 600) var run_speed := 238.0
## 从静止到全速的时间（秒）。地面松键和反向会更快地减速。
@export_range(0.02, 0.25, 0.01) var run_up_time := 0.08
## 空中水平加速度相对地面的比例。
@export_range(0.1, 1.0, 0.05) var air_control := 0.7
@export_group("Jump")
@export_range(100, 750) var jump_speed := 465.0
@export_range(400, 2000) var gravity := 1250.0
## 提前松开跳跃键时，保留的最大上升速度占起跳速度的比例。
@export_range(0.2, 1.0, 0.05) var jump_release_ratio := 0.50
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
var awaiting_control := false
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
var crouched := false
var jump_started := false
var dash_started := false

@onready var body_collision: CollisionShape2D = $CollisionShape2D
@onready var standing_shape := body_collision.shape as RectangleShape2D
@onready var standing_offset := body_collision.position
@onready var body := $Body as Polygon2D
@onready var standing_body_offset := body.position

var crouching_shape := RectangleShape2D.new()
var head_clearance := RectangleShape2D.new()
var art: PlayerArt

func _ready() -> void:
	crouching_shape.size = Vector2(standing_shape.size.x, CROUCH_HEIGHT)
	head_clearance.size = Vector2(standing_shape.size.x - safe_margin * 2.0, standing_shape.size.y - CROUCH_HEIGHT)
	art = PlayerArt.new()
	art.name = "Art"
	art.position.y = -2.0
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(art)
	art.configure(PlayerArt.frames_for("inner" if collision_mask == 2 else "outer"))

func set_crouched(value: bool) -> void:
	if value == crouched:
		return
	var lower := (standing_shape.size.y - CROUCH_HEIGHT) * 0.5 if value else 0.0
	crouched = value
	body_collision.position = standing_offset + Vector2(0, lower)
	body_collision.shape = crouching_shape if crouched else standing_shape
	body.scale.y = body_collision.shape.size.y / standing_shape.size.y
	body.position = standing_body_offset + Vector2(0, lower)

func update_crouch() -> void:
	if controlled and is_on_floor() and dash_time <= 0.0 and Input.is_action_pressed("crouch"):
		set_crouched(true)
	elif crouched:
		var query := PhysicsShapeQueryParameters2D.new()
		query.shape = head_clearance
		query.transform = global_transform.translated_local(standing_offset - Vector2(0, CROUCH_HEIGHT * 0.5))
		query.collision_mask = collision_mask
		query.exclude = [get_rid()]
		if get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty():
			set_crouched(false)

func reset_motion() -> void:
	set_crouched(false)
	jump_started = false
	dash_started = false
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

func horizontal_input() -> float:
	return Input.get_axis("left", "right") if controlled else 0.0

func _physics_process(delta: float) -> void:
	jump_started = false
	dash_started = false
	if finished or awaiting_control:
		return
	update_crouch()
	buffer = maxf(0, buffer - delta)
	grace = coyote_time if can_jump else maxf(0, grace - delta)
	var direction := horizontal_input()
	if direction and dash_time <= 0:
		facing = signf(direction)
	var jump_pressed := controlled and not crouched and (queued_jump or Input.is_action_just_pressed("jump"))
	var dash_pressed := controlled and not crouched and (queued_dash or Input.is_action_just_pressed("dash"))
	queued_jump = false
	queued_dash = false
	if jump_pressed:
		buffer = jump_buffer_time
	elif crouched:
		buffer = 0.0
	if charged and dash_pressed:
		dash_started = true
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
		$Trail.stamp($Body)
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
		var speed := run_speed * CROUCH_SPEED_RATIO if crouched else run_speed
		velocity.x = move_toward(velocity.x, direction * speed, acceleration * delta)
	elif is_on_floor():
		velocity.x = 0.0
	if controlled and not crouched and (can_jump or grace > 0) and (jump_pressed or buffer > 0):
		jump_started = true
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
