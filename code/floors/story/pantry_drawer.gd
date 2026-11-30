extends Node2D

var triggered := false
func _process(_delta: float) -> void:
	var room = get_parent().get_parent()
	if triggered or not room.host or room.host.active != room or room.side != 1:
		return
	if absf(room.a.global_position.x - global_position.x) < 85:
		triggered = true
		create_tween().tween_property($Drawer, "position:x", 16.0, 0.32).set_trans(Tween.TRANS_SINE)
		$Click.play()
