extends "res://tests/art_binding/player_art.gd"

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	var tilt: float = actor.dash_direction * 0.22 if actor.dash_time > 0.0 else 0.0
	rotation = move_toward(rotation, tilt, delta * 5.0)
	queue_redraw()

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
