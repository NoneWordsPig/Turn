extends Area2D
## 可选的移动距离。设为零时为固定危险物。
@export var travel := Vector2.ZERO
@export_range(0.2, 12) var period := 3.0
var elapsed := 0.0
var origin: Vector2
## 标记为真时熄灭，例如表世界的水位达标后解除里侧危险。
@export var disabled_by: StringName

func _ready() -> void:
	origin = position

func _physics_process(delta: float) -> void:
	elapsed += delta
	position = origin + travel * (0.5 - 0.5 * cos(TAU * elapsed / period))
