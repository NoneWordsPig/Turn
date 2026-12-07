extends Node2D

## 与门或桥的 Channel 填相同的名称。
@export var channel: StringName = &"A"
@export_range(20, 160) var reach := 58.0

const MechanismArt = preload("res://scripts/rooms/mechanism_art.gd")
var skin: MechanismArt

func _ready() -> void:
	skin = MechanismArt.attach(self, "lever", Vector2(0, -10))
	$Base.hide()
	$Indicator.hide()
	$Label.hide()

func refresh(powered: bool) -> void:
	var action := "switch_on" if powered else "switch_off"
	skin.show_state("on" if powered else "off", action, "lever/" + action)
	$Indicator.rotation_degrees = 38 if powered else -38
	$Label.text = "%s · %s" % [channel, "ON" if powered else "OFF"]
