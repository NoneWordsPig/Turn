extends CanvasLayer

signal finished(index: int)

const Bindings = preload("res://main_menu/bindings.gd")
const SEQUENCES := [
	[["living", "一层生活区，独立护理舱。站钟指向下午两点，十天的培养程序结束。"], ["living", "营养液缓缓退去。许衡睁开眼，看见头顶的暖黄灯光。"]],
	[["memories/03_k14_survey", "巡天七号经过 K-14 时，耦合仪突然报警。"], ["memories/07_suspended_probe", "表侧的探针悬在半空，里侧的探针却已经触底。"]],
	[["memories/03_hydraulic_clamp", "老周锁死货轨。在另一侧，沈彻再也推不动锚点。"], ["memories/08_blank_identity", "暗号和手艺都对。危机来时，两人却作出了对方的选择。身份栏空着。"]],
	[["memories/05_network_return", "03:00:06。三百六十个节点把同一束回波送回标定台。"], ["memories/12_independent_lamp", "一层护理舱的绿灯仍亮着。门外，全站四十名队员已完全断联。"]],
	[["dock", "货轨停稳。茶水间的门闩终于安静下来。两侧的脚步在登艇口重合。"], ["dock", "出舱复核：已完成。记录人：许衡。\n我与我周旋久，宁作我。"]]
]

var scene_index := -1
var still := 0
var remaining := 0.0

func play(index: int, shot_index := 0) -> void:
	scene_index = index
	still = shot_index
	show()
	show_still()

func show_still() -> void:
	var shot: Array = SEQUENCES[scene_index][still]
	$Image.texture = load("res://assets/art/story/%s.png" % shot[0])
	$Caption.text = shot[1]
	$Skip.text = Bindings.hint("skip_cutscene") + " 跳过"
	remaining = 4.8

func _process(delta: float) -> void:
	if scene_index < 0:
		return
	remaining -= delta
	if Input.is_action_just_pressed("skip_cutscene"):
		finish()
	elif remaining <= 0.0:
		if still + 1 < SEQUENCES[scene_index].size():
			still += 1
			show_still()
		else:
			finish()

func finish() -> void:
	var index := scene_index
	scene_index = -1
	hide()
	finished.emit(index)
