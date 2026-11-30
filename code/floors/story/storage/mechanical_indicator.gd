extends Sprite2D

@export var flag: StringName

func evaluate(room) -> void:
	frame = int(room.input_on(flag))
