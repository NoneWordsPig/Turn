extends Camera2D

var shake: Tween
var shake_x := 0.0:
	set(value):
		offset.x += value - shake_x
		shake_x = value

func play_dash_shake(kick: float) -> void:
	if shake:
		shake.kill()
	shake_x = kick
	if is_zero_approx(kick):
		return
	shake = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	shake.tween_property(self, "shake_x", -kick * 0.45, 0.04)
	shake.tween_property(self, "shake_x", 0.0, 0.06)
