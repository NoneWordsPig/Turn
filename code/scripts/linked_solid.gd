extends StaticBody2D

## 与开关的 Channel 一致。通电出现可做桥，断电出现可做门。
@export var channel: StringName = &"A"
@export var solid_when_powered := true

func refresh(powered: bool) -> void:
	var solid := powered == solid_when_powered
	$CollisionShape2D.disabled = not solid
	$Plate.modulate.a = 1.0 if solid else 0.18
	$Label.text = str(channel)
