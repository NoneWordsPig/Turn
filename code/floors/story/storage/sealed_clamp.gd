extends Sprite2D

@export var trigger: StringName
var energized := false
var recoil: Tween

func evaluate(room) -> void:
	var active: bool = room.input_on(trigger)
	if active and not energized:
		if recoil:
			recoil.kill()
		offset.x = 0
		recoil = create_tween().set_trans(Tween.TRANS_SINE)
		for excursion: float in [3, -2, 2, -1, 0]:
			recoil.tween_property(self, "offset:x", excursion, 0.075)
	energized = active
