extends "res://floors/story/memory.gd"

func play_transition(index: int) -> void:
	var reel: Dictionary = BOARD.data.reels[index - 1]
	play_film(load("res://assets/narrative/shorts/" + str(reel.video)))
