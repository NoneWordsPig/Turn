extends Label
## A stamped circle remains readable when the inactive world is tinted.
@export var flag: StringName
@export var caption: String

func evaluate(room) -> void:
	var lit: bool = room.input_on(flag)
	text = ("● " if lit else "○ ") + caption
	self_modulate = Color("#a1f0cf") if lit else Color("#e7cba3")
