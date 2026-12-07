extends Node2D
const Bindings = preload("res://main_menu/bindings.gd")

const SURFACE_ENGAGED = preload("res://assets/art/coupled_anchor_scene_lab_strained_00.png")
const INNER_ENGAGED = preload("res://assets/art/coupled_anchor_scene_inner_strained_00.png")
const DOOR_OPEN = preload("res://assets/art/sliding_door_scene_lab_open_00.png")
var discovered := false
var inner := false
var engaged := false
var completed := false

func _ready() -> void:
	$Surface.show()
	$Inner.hide()
	$Body/Camera2D.enabled = false
	$Soul/Camera2D.enabled = false
	$Camera.make_current()
	$Body.controlled = true
	$Soul.hide()
	$Soul.set_physics_process(false)

func show_inner(value: bool) -> void:
	inner = value
	$Inner.visible = value
	$Soul.visible = value
	($Soul if value else $Body).get_node("Sounds").cue("inner" if value else "outer")
	$Soul.controlled = value
	$Body.controlled = not value
	$Body.modulate.a = 0.72 if value else 1.0
	$Surface/Wall.visible = not value
	$Surface/Architecture.visible = not value
	$Surface.z_index = 1 if value else 0
	$Surface.modulate.a = 0.19 if value else 1.0
	$HUD/Title.text = "02    实验区   /   里侧标定" if value else "02    实验区   /   观察廊"

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("reset_level"):
		get_tree().change_scene_to_file("res://scenes/story/quarters/Quarters.tscn")
		return
	var fell: bool = $Body.position.y > 600 or $Soul.position.y > 600
	if fell:
		get_node("/root/RespawnFade").play(get_tree().reload_current_scene)
		return
	if Input.is_action_just_pressed("reset"):
		get_tree().reload_current_scene()
		return
	if completed:
		if $HUD/Reader.visible and Input.is_action_just_pressed("interact"):
			$HUD/Reader.dismiss()
		return
	var use := Input.is_action_just_pressed("interact")
	if discovered and Input.is_action_just_pressed("turn"):
		show_inner(not inner)
	var hint := ""
	if inner:
		if near($Soul, $Inner/Anchor):
			hint = "锚点已入位。按 {turn} 回到肉身。" if engaged else "{interact} 将试装锚点拨回刻线"
			if use and not engaged:
				engaged = true
				$Inner/Anchor.texture = INNER_ENGAGED
				$Surface/PairedSample.texture = SURFACE_ENGAGED
				create_tween().tween_property($Surface/PairedSample, "position:x", $Surface/PairedSample.position.x + 12, 0.22)
				$Surface/Gate/Collider.set_deferred("disabled", true)
				$Surface/Gate/Panel.texture = DOOR_OPEN
		elif engaged:
			hint = "表侧传来门闩声。按 {turn} 回到肉身。"
		elif $Soul.position.x < $Inner/Anchor.position.x - 210:
			hint = "肉身留在表侧。按住 {crouch}，向右穿过检修夹层。"
		else:
			hint = "长按 {jump} 跳上两级检修台，找到带配对标记的锚点。"
	elif near($Body, $Surface/Tag):
		hint = "{interact} 读取 E-07 转运标签"
		if use and engaged:
			completed = true
			$Body.finished = true
			$Soul.finished = true
			$HUD/Reader.present("E-07 转运标签\n\nE-07 封装试件已转三层重件区，准备做大负载测试。生活区送来的试装件沿用同类标记。\n\n许衡收起标签，记下了货梯的层号。")
			hint = "观察廊完成     ·     {reset} 重试本关"
	elif near($Body, $Surface/Window) and not discovered:
		hint = "{interact} 对齐观测窗刻线"
		if use:
			discovered = true
			$Soul.position.x = $Body.position.x
			$Soul.set_physics_process(true)
			show_inner(true)
			hint = "刻线重合，脚下却低了一格。按 {turn} 可以回到窗边的肉身。"
	elif not discovered:
		hint = "维修工单指向观察窗。靠近刻线，按 {interact} 查看。"
	elif engaged:
		hint = "配对试件偏移，普通箱留在原处。穿过右侧闸门查看转运标签。"
	else:
		hint = "闸门仍锁着。按 {turn} 到里侧检查配对试件。"
	$HUD/Hint.text = Bindings.format_hints(hint)

func near(actor: Node2D, station: Node2D) -> bool:
	return actor.global_position.distance_to(station.global_position) <= 50.0
