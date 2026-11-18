extends CharacterBody2D

@export_range(60, 600) var run_speed := 238.0
@export_range(100, 750) var jump_speed := 465.0
@export_range(400, 2000) var gravity := 1250.0
var controlled := false
var finished := false
var can_jump := false

func _physics_process(delta: float) -> void:
	if finished:
		return
	if controlled:
		velocity.x = Input.get_axis("left", "right") * run_speed
	elif is_on_floor():
		velocity.x = 0.0
	velocity.y += gravity * delta
	if controlled and can_jump and Input.is_action_just_pressed("jump"):
		velocity.y = -jump_speed
	move_and_slide()
	can_jump = is_on_floor()
