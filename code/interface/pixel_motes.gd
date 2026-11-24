extends Node2D
## 独立的寿命、漂移和闪烁相位。绘制对齐像素的核心和低亮度外圈。
@export var area := Vector2(375, 240)
@export var count := 34
@export var spread_seed := 193
var motes: Array[Vector4] = []
var clock := 0.0

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = spread_seed
	for i in count:
		motes.append(Vector4(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	var blend := CanvasItemMaterial.new()
	blend.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = blend

func _process(delta: float) -> void:
	if is_visible_in_tree():
		clock += delta
		queue_redraw()

func _draw() -> void:
	for i in motes.size():
		var mote := motes[i]
		var spark := i % 5 == 0
		var lifetime := (1.4 + mote.y) if spark else (5.0 + mote.y * 6.0)
		var age := fposmod(mote.z + clock / lifetime, 1.0)
		var flicker := 0.5 + 0.5 * sin(clock * (2.0 + mote.w * 3.0) + mote.x * TAU)
		var light := sin(age * PI) * lerpf(0.08, 1.0, flicker * flicker)
		var point := Vector2((mote.x - 0.5) * area.x + sin(age * TAU + mote.z) * 10.0, (0.5 - age) * area.y)
		if spark:
			point = Vector2((mote.x - 0.5) * area.x * 0.56 + age * 13.0, area.y * 0.4 - age * area.y * 0.55)
		point = point.round()
		var tint := Color("#eda958") if spark else Color("#68d8c5")
		draw_rect(Rect2(point - Vector2(3, 3), Vector2(7, 7)), Color(tint, light * 0.10))
		draw_rect(Rect2(point - Vector2.ONE, Vector2(3, 3)), Color(tint, light * 0.40))
		draw_rect(Rect2(point, Vector2(1, 2 if spark else 1)), Color("#fff5ca", light))
		if spark:
			draw_rect(Rect2(point + Vector2(-1, 3), Vector2(1, 3)), Color(tint, light * 0.35))
		elif flicker > 0.86:
			draw_rect(Rect2(point - Vector2(3, 0), Vector2(7, 1)), Color(tint, light * 0.42))
