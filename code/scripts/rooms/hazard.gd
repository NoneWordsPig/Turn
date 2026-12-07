@tool
extends Area2D
const MechanismArt = preload("res://scripts/rooms/mechanism_art.gd")
const TIP_DIRECTIONS := [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]
const HIT_CENTER := Vector2(0, -4)
const ART_CENTER := Vector2(0, -2)
const CELL_EDGE_OFFSET := 9.0
var skin: MechanismArt

## 刺尖朝向。旋转贴图与伤害区域，Travel 仍按世界所在坐标轴移动。
@export_enum("上", "右", "下", "左") var direction: int = 0:
	set(value):
		direction = value
		if is_node_ready():
			update_direction()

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
	set_physics_process(not Engine.is_editor_hint())
	if Engine.is_editor_hint():
		update_direction()
		return
	origin = position
	if not mount_path.is_empty():
		var target := get_node_or_null(mount_path)
		if target and target.get_parent() == get_parent() and target.is_in_group("movers"):
			mount = target
	if has_node("Teeth"):
		skin = MechanismArt.attach(self, "spikes", ART_CENTER)
		skin.scale.x = 1.6
		$Teeth.hide()
	update_direction()

func brush_offset() -> Vector2:
	return -TIP_DIRECTIONS[direction] * CELL_EDGE_OFFSET

func update_direction() -> void:
	var angle := direction * PI / 2.0
	var hitbox: CollisionShape2D = $CollisionShape2D
	hitbox.position = HIT_CENTER.rotated(angle)
	hitbox.rotation = angle
	$Teeth.rotation = angle
	if skin:
		skin.position = ART_CENTER.rotated(angle)
		skin.rotation = angle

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
