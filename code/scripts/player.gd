extends CharacterBody2D

@export_range(60, 600) var run_speed := 238.0
@export_range(100, 750) var jump_speed := 465.0
@export_range(400, 2000) var gravity := 1250.0
var controlled := false
var finished := false
var can_jump := false
@export_range(300, 1000) var dash_speed := 530.0
@export_range(0.05, 0.35) var dash_duration := 0.15
@export_range(0.1, 2) var dash_cooldown := 0.35
@export var recharge_on_ground := true
var facing := 1.0
var dash_time := 0.0
var cooldown := 0.0
var charged := true
var grace := 0.0
var buffer := 0.0

func reset_motion() -> void:
	velocity = Vector2.ZERO
	dash_time = 0
	cooldown = 0
	grace = 0
	buffer = 0
	can_jump = false
	charged = true

func _physics_process(delta: float) -> void:
	if finished:
		return
	cooldown = maxf(0, cooldown - delta)
	buffer = maxf(0, buffer - delta)
	grace = 0.08 if can_jump else maxf(0, grace - delta)
	var direction := Input.get_axis("left", "right") if controlled else 0.0
	if direction and dash_time <= 0:
		facing = signf(direction)
	if can_jump or not recharge_on_ground:
		charged = true
	if controlled and Input.is_action_just_pressed("jump"):
		buffer = 0.1
	if controlled and charged and cooldown <= 0 and Input.is_action_just_pressed("dash"):
		dash_time = dash_duration
		cooldown = dash_cooldown
		charged = false
	if dash_time > 0:
		velocity = Vector2(facing * dash_speed, 0)
		dash_time -= delta
		move_and_slide()
		if is_on_wall():
			dash_time = 0
		can_jump = is_on_floor()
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
