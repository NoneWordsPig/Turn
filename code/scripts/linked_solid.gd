@tool
extends StaticBody2D

## 与开关的 Channel 一致。通电出现可做桥，断电出现可做门。
@export var channel: StringName = &"A"
@export var solid_when_powered := true
## 每格 32 像素。允许 0.5 格等薄板尺寸。
@export var size_in_tiles := Vector2(1, 4):
	set(value):
		size_in_tiles = value.max(Vector2.ONE / 32)
		if is_node_ready():
			update_geometry()
## 画笔创建的实例使用左上格点，之后从这一角向右下调整大小。
@export_storage var corner_origin := false:
	set(value):
		corner_origin = value
		if is_node_ready():
			update_geometry()

func _ready() -> void:
	update_geometry()

func update_geometry() -> void:
	var extent := size_in_tiles * 32
	var corner := Vector2.ZERO if corner_origin else -extent * 0.5
	var center := corner + extent * 0.5
	var collider: CollisionShape2D = $CollisionShape2D
	collider.shape.size = extent
	collider.position = center
	$Plate.polygon = PackedVector2Array([corner, corner + Vector2(extent.x, 0),
		corner + extent, corner + Vector2(0, extent.y)])
	$Label.position = center + Vector2(-6, -26)

func refresh(powered: bool) -> void:
	var solid := powered == solid_when_powered
	$CollisionShape2D.disabled = not solid
	$Plate.modulate.a = 1.0 if solid else 0.18
	$Label.text = str(channel)
