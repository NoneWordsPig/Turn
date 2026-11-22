extends AnimatedSprite2D

@onready var actor = get_parent()


func _ready() -> void:
	actor.get_node("Body").hide()
	actor.get_node("Trail").hide()
	play(&"idle")


func _physics_process(_delta: float) -> void:
	flip_h = actor.facing < 0.0
	if not actor.is_on_floor() or actor.dash_time > 0.0:
		# The current assets only cover grounded motions.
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
