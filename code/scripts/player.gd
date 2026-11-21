extends CharacterBody2D

@export_range(60, 600) var run_speed := 238.0
@export_range(100, 750) var jump_speed := 465.0
@export_range(400, 2000) var gravity := 1250.0
var controlled := false
var finished := false
var can_jump := false
@export_range(300, 1000) var dash_speed := 530.0
@export_range(0.05, 0.35) var dash_duration := 0.15
## 蓄力先向背后挪动这段距离；碰墙会提前停下。
@export_range(0, 8) var anticipation_distance := 4.0
const ANTICIPATION_TIME := 0.04
var windup_left := 0.0
var dash_direction := 1.0
var facing := 1.0
var dash_time := 0.0
var charged := true
var grace := 0.0
var buffer := 0.0

func reset_motion() -> void:
	velocity = Vector2.ZERO
	dash_time = 0
	windup_left = 0
	$Trail.clear()
	grace = 0
	buffer = 0
	can_jump = false
	charged = true

func _physics_process(delta: float) -> void:
	if finished:
		return
	buffer = maxf(0, buffer - delta)
	grace = 0.08 if can_jump else maxf(0, grace - delta)
	var direction := Input.get_axis("left", "right") if controlled else 0.0
	if direction and dash_time <= 0 and windup_left <= 0:
		facing = signf(direction)
	if controlled and Input.is_action_just_pressed("jump"):
		buffer = 0.1
	if controlled and charged and Input.is_action_just_pressed("dash"):
		dash_direction = facing
		windup_left = ANTICIPATION_TIME if anticipation_distance > 0 else 0.0
		dash_time = dash_duration
		charged = false
		grace = 0
		buffer = 0
		can_jump = false
	if windup_left > 0:
		var step := minf(delta, windup_left)
		windup_left -= step
		velocity = Vector2.ZERO
		move_and_collide(Vector2.LEFT * dash_direction * anticipation_distance * step / ANTICIPATION_TIME)
		return
	if dash_time > 0:
		velocity = Vector2(dash_direction * dash_speed, 0)
		dash_time -= delta
		$Trail.stamp($Body)
		move_and_slide()
		if is_on_wall():
			dash_time = 0
		return
	if controlled:
		velocity.x = direction * run_speed
	elif is_on_floor():
		velocity.x = 0.0
	velocity.y += gravity * delta
	if controlled and grace > 0 and buffer > 0:
		velocity.y = -jump_speed
		grace = 0
		buffer = 0
	move_and_slide()
	if controlled and direction:
		for index in get_slide_collision_count():
			var hit := get_slide_collision(index)
			if absf(hit.get_normal().x) > 0.9 and hit.get_collider().has_method("push"):
				hit.get_collider().push(self, direction, delta)
	can_jump = is_on_floor()
	if can_jump:
		charged = true
