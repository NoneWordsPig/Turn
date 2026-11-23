extends "res://scripts/rooms/hazard.gd"

@export var dimensions := Vector2(44, 14)
@export var glow := Color("#dfa257")

func _ready() -> void:
	super._ready()
	var half := dimensions * 0.5
	var rectangle := RectangleShape2D.new()
	rectangle.size = dimensions
	$CollisionShape2D.shape = rectangle
	$Teeth.polygon = PackedVector2Array([
		-half, Vector2(half.x, -half.y), half, Vector2(-half.x, half.y),
	])
	$Teeth.color = glow
