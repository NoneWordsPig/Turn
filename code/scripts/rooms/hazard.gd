extends Area2D
const MechanismArt = preload("res://scripts/rooms/mechanism_art.gd")
var skin: MechanismArt

## 可选的移动距离。设为零时为固定危险物。
@export var travel := Vector2.ZERO
@export_range(0.2, 12) var period := 3.0
var elapsed := 0.0
var origin: Vector2
## 标记为真时熄灭，例如表世界的水位达标后解除里侧危险。
## 绑定同一世界中的活塞或电梯，保留编辑时地刺与头部的位置差。
@export_node_path("StaticBody2D") var mount_path: NodePath
var mount: StaticBody2D
@export var disabled_by: StringName

func _ready() -> void:
	origin = position
	if not mount_path.is_empty():
		var target := get_node_or_null(mount_path)
		if target and target.get_parent() == get_parent() and target.is_in_group("movers"):
			mount = target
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
	var offset := Vector2.ZERO
	if is_instance_valid(mount):
		offset = mount.position - Vector2(mount.get("home"))
	position = origin + offset + travel * (0.5 - 0.5 * cos(TAU * elapsed / period))
