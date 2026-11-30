extends "res://scripts/rooms/level_start.gd"
## 肉身越界时，把仍留在上一间的灵带到下一间的安全起点。
## 灵可以独自探路。两人在房内换侧时各自保留位置与速度。
func _on_room_entered(actor: CharacterBody2D, previous: Node2D, destination: Node2D) -> void:
	if actor == a and residents[b] == previous:
		place_at_entry(b, destination, destination.get_node("Entries/Start"))
	super(actor, previous, destination)

func _physics_process(delta: float) -> void:
	if completed and not get_tree().paused and map.next_floor.is_empty() and Input.is_action_just_pressed("interact"):
		get_node("/root/GameSession").return_to_title()
		return
	super(delta)
	if completed and map.next_floor.is_empty():
		active.status.text = "四层挑战完成　　" + Bindings.hint("interact") + " 返回标题"
