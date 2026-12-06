extends "res://floors/story/memory.gd"

const Preview = preload("res://floors/story/cutscene_preview.gd")
@onready var film: VideoStreamPlayer = $Film

func _ready() -> void:
	film.finished.connect(finish)

func play(index: int, shot_index := 0) -> void:
	if index < 1 or index > Preview.BOARD.data.reels.size():
		super(index, shot_index)
		return
	scene_index = index
	var reel: Dictionary = Preview.BOARD.data.reels[index - 1]
	film.stream = load(Preview.FILM_DIR + str(reel.video))
	$Image.hide()
	$Caption.hide()
	$Skip.text = Bindings.hint("skip_cutscene") + " 跳过"
	show()
	film.show()
	film.play()

func _process(delta: float) -> void:
	if not film.visible:
		super(delta)
	elif (Input.is_action_just_pressed("skip_cutscene")
			and film.stream_position * 1000 >= float(Preview.BOARD.data.skip.protection_ms)):
		film.stop()
		finish()
