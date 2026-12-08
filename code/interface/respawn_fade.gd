extends CanvasLayer

const FADE_SECONDS := 0.40
const BLACK_HOLD := 0.16
var transition: Tween
var pending: Array[Callable] = []
var resume_on_reveal := false

func play(at_black: Callable, fade_out := FADE_SECONDS, hold_before_switch := 0.0) -> void:
	if pending.has(at_black):
		return
	pending.append(at_black)
	# Two actors can die on the same physics tick. Use the same blackout for both.
	if pending.size() > 1:
		return
	if transition:
		transition.kill()
	if not visible:
		$Black.color.a = 0.0
	show()
	if not get_tree().paused:
		resume_on_reveal = true
		get_tree().paused = true
	transition = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	transition.tween_property($Black, "color:a", 1.0, fade_out * (1.0 - $Black.color.a))
	if hold_before_switch > 0.0:
		transition.tween_interval(hold_before_switch)
	transition.tween_callback(restore_at_black)
	if hold_before_switch == 0.0:
		transition.tween_interval(BLACK_HOLD)
	transition.tween_callback(resume_gameplay)
	transition.tween_property($Black, "color:a", 0.0, FADE_SECONDS)
	transition.tween_callback(hide)

func restore_at_black() -> void:
	for callback in pending:
		if callback.is_valid():
			callback.call()
	pending.clear()

func resume_gameplay() -> void:
	if resume_on_reveal:
		get_tree().paused = false
		resume_on_reveal = false
