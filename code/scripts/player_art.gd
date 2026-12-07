extends AnimatedSprite2D

const ROOT := "res://assets/art/chatactors"
const CLIPS := {
	&"idle": ["standing/idle", 5.0, true],
	&"start": ["running/start", 36.0, false],
	&"loop": ["running/loop", 18.0, true],
	&"stop": ["running/stop", 36.0, false],
	&"squat_enter": ["squatting/enter", 24.0, false],
	&"squat_hold": ["squatting/hold", 6.0, true],
	&"squat_walk_start": ["squatting/walk_start", 24.0, false],
	&"squat_walk": ["squatting/walk", 12.0, true],
	&"squat_walk_stop": ["squatting/walk_stop", 24.0, false],
	&"squat_exit": ["squatting/exit", 24.0, false],
	&"press_tap": ["pressing/tap", 24.0, false],
	&"push_once": ["pull_push/push_once", 24.0, false],
	&"pull_once": ["pull_push/pull_once", 24.0, false],
	&"push_start": ["pull_push/push_start", 24.0, false],
	&"push_loop": ["pull_push/push_loop", 14.0, true],
	&"push_hold": ["pull_push/push_hold", 6.0, true],
	&"push_end": ["pull_push/push_end", 24.0, false],
	&"pull_start": ["pull_push/pull_start", 24.0, false],
	&"pull_loop": ["pull_push/pull_loop", 14.0, true],
	&"pull_hold": ["pull_push/pull_hold", 6.0, true],
	&"pull_end": ["pull_push/pull_end", 24.0, false],
}

static var world_frames: Dictionary[String, SpriteFrames] = {}

var action_clip: StringName
@onready var actor = get_parent()

static func frames_for(world: String) -> SpriteFrames:
	if world_frames.has(world):
		return world_frames[world]
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for clip: StringName in CLIPS:
		var spec: Array = CLIPS[clip]
		var path: PackedStringArray = spec[0].split("/")
		var folder := "%s/%s/%s/%s" % [ROOT, path[0], world, path[1]]
		var files := ResourceLoader.list_directory(folder)
		files.sort()
		frames.add_animation(clip)
		frames.set_animation_speed(clip, spec[1])
		frames.set_animation_loop(clip, spec[2])
		for file in files:
			if file.ends_with(".png"):
				var frame_texture := load(folder.path_join(file)) as Texture2D
				if frame_texture:
					frames.add_frame(clip, frame_texture)
	world_frames[world] = frames
	return frames

func configure(frames: SpriteFrames) -> void:
	if frames.get_frame_count(&"idle") == 0:
		return
	sprite_frames = frames
	actor.get_node("Body").hide()
	actor.get_node("Trail").hide()
	play(&"idle")

func play_action(clip: StringName) -> void:
	if sprite_frames and sprite_frames.get_frame_count(clip) > 0:
		action_clip = clip
		play(clip)

func clear_action() -> void:
	if action_clip:
		action_clip = &""
		play(&"idle")

func _physics_process(delta: float) -> void:
	if not sprite_frames:
		return
	flip_h = actor.facing < 0.0
	var tilt: float = actor.dash_direction * 0.22 if actor.dash_time > 0.0 else 0.0
	rotation = move_toward(rotation, tilt, delta * 5.0)
	queue_redraw()
	if action_clip:
		if is_playing() and actor.controlled and actor.is_on_floor() and not actor.crouched and actor.dash_time <= 0.0:
			return
		clear_action()
	var moving: bool = actor.controlled and not is_zero_approx(Input.get_axis("left", "right")) and absf(actor.get_real_velocity().x) > 4.0
	if actor.crouched and sprite_frames.get_frame_count(&"squat_hold") > 0:
		update_squat(moving)
		return
	if not actor.is_on_floor() or actor.dash_time > 0.0:
		# Use the first idle frame when no dedicated pose is available.
		animation = &"idle"
		set_frame_and_progress(0, 0.0)
		pause()
		return

	if String(animation).begins_with("squat_"):
		if animation != &"squat_exit":
			play(&"squat_exit")
			return
		if is_playing():
			return
	if moving:
		if animation != &"start" and animation != &"loop":
			play(&"start")
		elif not is_playing():
			play(&"loop")
	elif animation == &"start" or animation == &"loop":
		play(&"stop")
	elif not is_playing():
		play(&"idle")

func update_squat(moving: bool) -> void:
	match animation:
		&"squat_enter", &"squat_walk_stop":
			if not is_playing():
				play(&"squat_walk_start" if moving else &"squat_hold")
		&"squat_hold":
			if moving:
				play(&"squat_walk_start")
		&"squat_walk_start", &"squat_walk":
			if not moving:
				play(&"squat_walk_stop")
			elif not is_playing():
				play(&"squat_walk")
		_:
			play(&"squat_enter")

func _draw() -> void:
	if not sprite_frames or not sprite_frames.has_animation(animation):
		return
	var trail = actor.get_node("Trail")
	if trail.marks.is_empty():
		return
	var texture := sprite_frames.get_frame_texture(animation, frame)
	if not texture:
		return
	for index in trail.marks.size():
		var strength: float = 1.0 - trail.ages[index] / trail.LIFETIME
		var scale_x := -1.0 if flip_h else 1.0
		draw_set_transform(to_local(trail.marks[index]) + Vector2(0, -2), 0, Vector2(scale_x, 1))
		draw_texture(texture, -texture.get_size() * 0.5, Color(0.76, 0.83, 0.97, strength * 0.35))
