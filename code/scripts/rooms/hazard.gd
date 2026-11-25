extends Area2D
const MechanismArt = preload("res://scripts/rooms/mechanism_art.gd")
var skin: MechanismArt

## 可选的移动距离。设为零时为固定危险物。
@export var travel := Vector2.ZERO
@export_range(0.2, 12) var period := 3.0
var elapsed := 0.0
var origin: Vector2
## 标记为真时熄灭，例如表世界的水位达标后解除里侧危险。
@export var disabled_by: StringName

func _ready() -> void:
	origin = position
	if has_node("Teeth"):
		skin = MechanismArt.attach(self, "spikes", Vector2(0, -2))
		skin.scale.x = 1.6
		$Teeth.hide()

func touches_actor(actor: CharacterBody2D) -> bool:
	# Area2D 的重叠列表要到下一次物理更新才刷新，黑屏期间角色可能已经回到重生点。
	var spikes: CollisionShape2D = $CollisionShape2D
	var body: CollisionShape2D = actor.get_node("CollisionShape2D")
	return not spikes.disabled and not body.disabled and spikes.shape.collide(
		spikes.global_transform, body.shape, body.global_transform)

func set_safe(disabled: bool) -> void:
	if skin:
		var action := "disarm" if disabled else "arm"
		skin.show_state("safe" if disabled else "armed", action, "spikes/" + action)

func _physics_process(delta: float) -> void:
	elapsed += delta
	position = origin + travel * (0.5 - 0.5 * cos(TAU * elapsed / period))
