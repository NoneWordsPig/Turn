extends CanvasLayer

signal finished(index: int)

const Bindings = preload("res://main_menu/bindings.gd")
const BOARD = preload("res://assets/narrative/shorts/storyboard.json")
const OPENING = preload("res://assets/narrative/opening_eyes.ogv")
const ENDING = preload("res://assets/narrative/ending.ogv")
const FADE_OUT_SECONDS := 0.55
const ENDING_BLACK_HOLD := 1.5
const ENDING_VOLUME_DB := -12.0
const SEQUENCES := [
	[["memories/03_k14_survey", "巡天七号经过 K-14 时，耦合仪突然报警。"], ["memories/07_suspended_probe", "表侧的探针悬在半空，里侧的探针却已经触底。"]],
	[["memories/03_hydraulic_clamp", "老周锁死货轨。在另一侧，沈彻再也推不动锚点。"], ["memories/08_blank_identity", "暗号和手艺都对。危机来时，两人却作出了对方的选择。身份栏空着。"]],
	[["memories/05_network_return", "03:00:06。三百六十个节点把同一束回波送回标定台。"], ["memories/12_independent_lamp", "一层护理舱的绿灯仍亮着。门外，全站四十名队员已完全断联。"]]
]

var scene_index := -1
var still := 0
var remaining := 0.0
var leaving_cutscene := false
@onready var film: VideoStreamPlayer = $Film
@onready var ending_music: AudioStreamPlayer = $EndingMusic

func _ready() -> void:
	film.finished.connect(_leave_cutscene.bind(true))

func play(index: int, shot_index := 0) -> void:
	scene_index = index
	still = shot_index
	show()
	$Skip.text = Bindings.hint("skip_cutscene") + " 跳过"
	if index == 0:
		play_film(OPENING)
	elif index == 4:
		ending_music.volume_db = ENDING_VOLUME_DB
		ending_music.play()
		play_film(ENDING)
	else:
		play_transition(index)

func play_transition(_index: int) -> void:
	$Image.show()
	$Caption.show()
	show_still()

func play_film(stream: VideoStream) -> void:
	$Image.hide()
	$Caption.hide()
	film.stream = stream
	film.show()
	film.play()
	film.modulate.a = 0.0
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(film, "modulate:a", 1.0, 0.4)

func _leave_cutscene(natural_end := false) -> void:
	if leaving_cutscene:
		return
	leaving_cutscene = true
	var fade = get_node("/root/RespawnFade")
	if scene_index == 4 and ending_music.playing:
		var score_fade := create_tween()
		score_fade.tween_property(ending_music, "volume_db", -60.0, FADE_OUT_SECONDS)
		score_fade.tween_callback(ending_music.stop)
	var hold := ENDING_BLACK_HOLD if scene_index == 4 and natural_end else 0.0
	fade.play(finish, FADE_OUT_SECONDS, hold)

func show_still() -> void:
	var shot: Array = SEQUENCES[scene_index - 1][still]
	$Image.texture = load("res://assets/art/story/%s.png" % shot[0])
	$Caption.text = shot[1]
	remaining = 4.8

func _process(delta: float) -> void:
	if scene_index < 0 or leaving_cutscene:
		return
	if film.visible:
		if (Input.is_action_just_pressed("skip_cutscene")
				and film.stream_position * 1000 >= float(BOARD.data.skip.protection_ms)):
			_leave_cutscene()
		return
	remaining -= delta
	if Input.is_action_just_pressed("skip_cutscene"):
		_leave_cutscene()
	elif remaining <= 0.0:
		if still + 1 < SEQUENCES[scene_index - 1].size():
			still += 1
			show_still()
		else:
			_leave_cutscene()

func finish() -> void:
	var index := scene_index
	scene_index = -1
	leaving_cutscene = false
	ending_music.stop()
	if film.visible:
		film.stop()
		film.hide()
		film.stream = null
	hide()
	finished.emit(index)
