extends Control

const Bindings = preload("res://main_menu/bindings.gd")
const BOARD = preload("res://assets/narrative/shorts/storyboard.json")
const FILM_DIR := "res://assets/narrative/shorts/"
const EXIT_FADE_SECONDS := 0.40

@onready var film: VideoStreamPlayer = $Frame/Film
var reels: Array = BOARD.data.reels
var reel_index := 0
var exiting := false
var initial_window_mode: Window.Mode
var changed_window_mode := false

func _ready() -> void:
	initial_window_mode = get_window().mode
	$Controls.text = "空格 暂停　 ← → 逐镜　 %s 下一段　 F11 全屏　 Esc 标题" % Bindings.hint("skip_cutscene")
	film.finished.connect(_next_reel)
	_play_reel(0)

func _play_reel(index: int) -> void:
	reel_index = wrapi(index, 0, reels.size())
	var paused := film.paused
	film.stream = load(FILM_DIR + str(reels[reel_index].video)) as VideoStream
	film.play()
	film.paused = paused
	$Header.text = reels[reel_index].title
	_update_position()

func _next_reel() -> void:
	if not exiting:
		_play_reel(reel_index + 1)

func shot_index() -> int:
	var shots: Array = reels[reel_index].shots
	var time_ms := roundi(film.stream_position * 1000)
	for i in range(shots.size() - 1, 0, -1):
		if time_ms >= int(shots[i].start_ms):
			return i
	return 0

func _process(_delta: float) -> void:
	_update_position()

func _update_position() -> void:
	var shots: Array = reels[reel_index].shots
	var index := shot_index()
	$Position.text = "过场 %d/%d　分镜 %d/%d　%.1f s　%s" % [
		reel_index + 1, reels.size(), index + 1, shots.size(), film.stream_position,
		"已暂停" if film.paused else "播放中",
	]

func seek_to(reel: int, shot: int) -> void:
	var target := wrapi(reel, 0, reels.size())
	if reel_index != target:
		_play_reel(target)
	var shots: Array = reels[reel_index].shots
	film.stream_position = float(shots[wrapi(shot, 0, shots.size())].start_ms) / 1000.0
	_update_position()

func seek_shot(direction: int) -> void:
	var index := shot_index() + direction
	if index < 0:
		seek_to(reel_index - 1, -1)
	elif index >= reels[reel_index].shots.size():
		seek_to(reel_index + 1, 0)
	else:
		seek_to(reel_index, index)

func _unhandled_input(event: InputEvent) -> void:
	if exiting or event.is_echo() or not event.is_pressed():
		return
	if event.is_action_pressed("skip_cutscene"):
		if film.stream_position * 1000 >= float(BOARD.data.skip.protection_ms):
			_next_reel()
	elif event is InputEventKey:
		match event.keycode:
			KEY_SPACE:
				film.paused = not film.paused
				_update_position()
			KEY_LEFT:
				seek_shot(-1)
			KEY_RIGHT:
				seek_shot(1)
			KEY_F11:
				var full := get_window().mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]
				get_window().mode = Window.MODE_WINDOWED if full else Window.MODE_FULLSCREEN
				changed_window_mode = true
			KEY_ESCAPE:
				exiting = true
				var fade := create_tween().set_parallel(true)
				fade.tween_property(self, "modulate:a", 0.0, EXIT_FADE_SECONDS)
				fade.tween_property(film, "volume_db", -60.0, EXIT_FADE_SECONDS)
				fade.finished.connect(GameSession.return_to_title)
			_:
				return
	else:
		return
	get_viewport().set_input_as_handled()

func _exit_tree() -> void:
	film.stop()
	if changed_window_mode:
		get_window().mode = initial_window_mode
