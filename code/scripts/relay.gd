extends Node2D

## 与门或桥的 Channel 填相同的名称。
@export var channel: StringName = &"A"
@export_range(20, 160) var reach := 58.0

func refresh(powered: bool) -> void:
	$Indicator.rotation_degrees = 38 if powered else -38
	$Label.text = "%s · %s" % [channel, "ON" if powered else "OFF"]
