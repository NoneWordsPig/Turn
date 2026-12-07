extends Sprite2D

@export var flag: StringName

@export var second_flag: StringName

func evaluate(room) -> void:
	frame = 2 if second_flag and room.input_on(second_flag) else int(room.input_on(flag))
