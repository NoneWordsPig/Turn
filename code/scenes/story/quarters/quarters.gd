extends Node2D
const Bindings = preload("res://main_menu/bindings.gd")

const REPORT := """培养启动报告｜第 0 日

实验体：许衡
胚胎已转入培养舱，预计培养周期十天。

先前的实验发现，部分神经末端的活动会在里侧留下可测的信号。我们在许衡的培养方案中减弱了其中一部分突触与里侧的联系，保留了读数最稳定的几个接触点。

手写备注
如果猜得没错，许衡醒来后，也许能在清醒时自己离开身体，再自己回来。我们姑且还叫它「灵魂出窍」吧。

出舱复核：待签。"""
const LADDER_REACH := 24.0
const CLIMB_SPEED := 136.0
const OBSERVATION_SCENE := "res://scenes/story/observation/Observation.tscn"

var witnessed := 0
var notice := "培养程序结束。舱门已解锁。"
var notice_time := 3.0
var climbing := false
var rung_distance := 0.0
@onready var body: CharacterBody2D = $Body
@onready var ladder: Node2D = $Surface/Ladder
@onready var ladder_top: Marker2D = $Surface/Ladder/Top

func _ready() -> void:
	$Surface.show()
	$Body/Camera2D.enabled = false
	$Camera.make_current()
	body.controlled = true

func _physics_process(delta: float) -> void:
	var fell := body.position.y > 600
	if fell:
		get_node("/root/RespawnFade").play(get_tree().reload_current_scene)
		return
	if Input.is_action_just_pressed("reset") or Input.is_action_just_pressed("reset_level"):
		get_tree().reload_current_scene()
		return
	if climbing:
		climb(delta)
		return
	var use := Input.is_action_just_pressed("interact")
	if $HUD/Reader.visible:
		if use:
			$HUD/Reader.dismiss()
			body.finished = false
		return
	var x := body.position.x
	var near_report := absf(x - $Surface/Report.position.x) < 52.0
	if use and near_report:
		$HUD/Reader.present(REPORT)
		body.finished = true
		return
	var near_ladder := body.is_on_floor() and absf(body.global_position.x - ladder.global_position.x) <= LADDER_REACH
	if near_ladder and Input.is_action_pressed("climb_up") and body.can_stand():
		body.reset_motion()
		body.finished = true
		climbing = true
		climb(delta)
		return
	if witnessed == 0 and x > $Surface/Latch.position.x - 108:
		shift($Surface/Latch, -12, "手动门闩自己跳开了一格。")
	elif witnessed == 1 and x > $Surface/Drawer.position.x - 108:
		shift($Surface/Drawer, 18, "抽屉滑了出来。里面的勺子撞上了隔板。")
	elif witnessed == 2 and x > $Surface/Cart.position.x - 108:
		shift($Surface/Cart, 26, "轨道小车也动了。旁边的椅子还在原处。")
	notice_time -= delta
	var hint := "{left} {right} 移动     {jump} 跳跃     {crouch} 下蹲"
	if near_report:
		hint = "{interact} 拾读培养报告"
	elif near_ladder:
		hint = "{climb_up} 沿梯子前往二层标定组"
	elif notice_time > 0:
		hint = notice + "     ·     {left} {right} 移动"
	$HUD/Hint.text = Bindings.format_hints(hint)

func climb(delta: float) -> void:
	var direction := Input.get_axis("climb_up", "crouch")
	var alignment := ladder.global_position.x - body.global_position.x
	var lateral_speed := clampf(alignment / delta, -CLIMB_SPEED, CLIMB_SPEED) if direction else 0.0
	body.velocity = Vector2(lateral_speed, direction * CLIMB_SPEED)
	var before := body.position.y
	body.move_and_slide()
	rung_distance += absf(body.position.y - before)
	if rung_distance >= 28:
		rung_distance = 0
		body.get_node("Sounds").cue("ladder")
	if direction < 0.0 and body.global_position.y <= ladder_top.global_position.y:
		if get_tree().change_scene_to_file(OBSERVATION_SCENE) != OK:
			$HUD/Hint.text = "二层观察廊无法加载。按 %s 退回梯脚。" % Bindings.hint("crouch")
		return
	if direction > 0.0 and body.is_on_floor():
		climbing = false
		body.finished = false
		return
	$HUD/Hint.text = Bindings.format_hints("{climb_up} 上爬     {crouch} 下爬")

func shift(item: Node2D, distance: float, message: String) -> void:
	witnessed += 1
	create_tween().tween_property(item, "position:x", item.position.x + distance, 0.42).set_trans(Tween.TRANS_SINE)
	notice = message
	notice_time = 2.8
