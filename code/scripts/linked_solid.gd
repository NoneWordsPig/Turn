@tool
extends StaticBody2D

const MechanismArt = preload("res://scripts/rooms/mechanism_art.gd")
var skin: MechanismArt


## 与开关的 Channel 一致。通电出现可做桥，断电出现可做门。
@export var channel: StringName = &"A"
@export var solid_when_powered := true
## 井口格栅只锁住主线方向，反向仍可回访。
@export_enum("双向", "拦下落", "拦上行") var passage_direction := 0
@export_enum("滑门", "伸缩桥") var artwork := 0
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
	if not Engine.is_editor_hint():
		var family := "bridge" if artwork == 1 else "sliding_door"
		skin = MechanismArt.attach(self, family)
		$Plate.hide()
		$Label.hide()
	update_geometry()

func update_geometry() -> void:
	var extent := size_in_tiles * 32
	var corner := Vector2.ZERO if corner_origin else -extent * 0.5
	# The authored rectangle fixes the deck's top edge, including old centred bridges.
	if artwork == 1:
		extent.y = minf(extent.y, 8.0)
	var center := corner + extent * 0.5
	var collider: CollisionShape2D = $CollisionShape2D
	collider.shape.size = extent
	collider.position = center
	collider.one_way_collision = passage_direction != 0
	collider.rotation = PI if passage_direction == 2 else 0.0
	if skin:
		if skin.device == "bridge":
			skin.scale = extent / Vector2(96, 16)
			skin.position = center - Vector2(0, 2 * skin.scale.y)
		else:
			skin.scale = extent / Vector2(32, 128)
			skin.position = center
	$Plate.polygon = PackedVector2Array([corner, corner + Vector2(extent.x, 0),
		corner + extent, corner + Vector2(0, extent.y)])
	$Label.position = center + Vector2(-6, -26)

func refresh(powered: bool) -> void:
	var solid := powered == solid_when_powered
	$CollisionShape2D.disabled = not solid
	$Plate.modulate.a = 1.0 if solid else 0.18
	$Label.text = str(channel)
	if skin:
		if skin.device == "bridge":
			var action := "deploy" if solid else "retract"
			skin.show_state(&"extended" if solid else &"retracted", action, "bridge/" + action)
		else:
			var action := "closing" if solid else "opening"
			skin.show_state(&"closed" if solid else &"open", action, "sliding_door/" + action)
