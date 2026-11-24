extends AnimatedSprite2D

@onready var actor = get_parent()


func configure(frames: SpriteFrames) -> void:
	if frames.get_frame_count(&"idle") == 0:
		return
	sprite_frames = frames
	actor.get_node("Body").hide()
	actor.get_node("Trail").hide()
	play(&"idle")


func _physics_process(_delta: float) -> void:
	if not sprite_frames:
		return
	flip_h = actor.facing < 0.0
	scale.y = actor.body.scale.y
	offset.y = 20.0 / scale.y - 20.0 # Keep the feet at the sprite's standing foot anchor.
	if actor.crouched or not actor.is_on_floor() or actor.dash_time > 0.0:
		# Use the first idle frame when no dedicated pose is available.
		animation = &"idle"
		set_frame_and_progress(0, 0.0)
		pause()
		return

	var wants_to_run: bool = actor.controlled and not is_zero_approx(Input.get_axis("left", "right"))
	var moved_on_ground := absf(actor.get_real_velocity().x) > 4.0
	if wants_to_run and moved_on_ground:
		if animation != &"start" and animation != &"loop":
			play(&"start")
		elif not is_playing():
			play(&"loop")
	elif animation == &"start" or animation == &"loop":
		play(&"stop")
	elif not is_playing():
		play(&"idle")
