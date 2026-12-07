extends "res://scripts/rooms/room.gd"

func _physics_process(delta: float) -> void:
	if flag_on(&"living_ring_release"):
		tutorial_hint = "闸门已打开。用表侧角色向右进入实验区。"
	elif flag_on(&"living_ring_transfer"):
		if side == 2:
			tutorial_hint = "两座桥已固定。按 {turn} 切回表侧。"
		else:
			tutorial_hint = "低梁下按住 {crouch} 蹲着前进，到对岸打开实验区闸门。"
	elif flag_on(&"living_ring_plate"):
		if side == 2:
			tutorial_hint = "沿台阶上去，过桥后按 {interact} 操作接力按钮。"
		else:
			tutorial_hint = "上层桥已放下。留在踏板上，按 {turn} 让里侧角色过桥。"
	elif side == 2:
		tutorial_hint = "按 {turn} 切到表侧，踩住踏板放下上层桥。"
	else:
		tutorial_hint = "踩住前方的踏板，为里侧角色放下上层桥。"
	super(delta)
