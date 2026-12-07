extends "res://scripts/rooms/level_start.gd"

@export_range(1, 4) var floor_number := 1
var memory

func _ready() -> void:
	super()
	var session = get_node("/root/GameSession")
	if session.active_slot == 0:
		return
	if not session.selected_start_room.is_empty():
		for room in rooms:
			if room.scene_file_path == session.selected_start_room:
				for flag in room.solo_start_flags:
					room.flags[StringName(flag)] = true
				for mirror_path in room.get_meta("test_entry_mirrors", PackedStringArray()):
					var mirror = get_node(mirror_path)
					mirror.slash = not mirror.slash
				for actor in [a, b]:
					place_at_entry(actor, room, room.get_node("Entries/Start"))
				select_side(1)
				break
		session.selected_start_room = ""
	memory = preload("res://floors/story/CourseMemory.tscn").instantiate()
	add_child(memory)
	memory.finished.connect(_finish_memory)
	if floor_number == 1 and get_tree().get_meta("story_opening", false):
		get_tree().remove_meta("story_opening")
		if active.scene_file_path == map.first_room:
			_play_memory(0)

func advance_floor() -> void:
	if memory:
		_play_memory(floor_number)
	elif map.next_floor.is_empty():
		get_node("/root/GameSession").return_to_title()
	else:
		super()

func _play_memory(index: int) -> void:
	get_tree().paused = true
	memory.play(index)

func _finish_memory(index: int) -> void:
	get_tree().paused = false
	if index == 4:
		get_node("/root/GameSession").return_to_title()
	elif index > 0:
		super.advance_floor()

func _exit_tree() -> void:
	if is_instance_valid(memory) and memory.scene_index >= 0:
		get_tree().paused = false
	super()

## 肉身越界时，把仍留在上一间的灵带到下一间的安全起点。
## 灵可以独自探路。两人在房内换侧时各自保留位置与速度。
func _on_room_entered(actor: CharacterBody2D, previous: Node2D, destination: Node2D) -> void:
	if actor == a and residents[b] == previous:
		place_at_entry(b, destination, destination.get_node("Entries/Start"))
	super(actor, previous, destination)

func _physics_process(delta: float) -> void:
	if completed and not get_tree().paused and map.next_floor.is_empty() and Input.is_action_just_pressed("interact"):
		if memory:
			_play_memory(4)
		else:
			get_node("/root/GameSession").return_to_title()
		return
	super(delta)
	if completed and map.next_floor.is_empty():
		active.status.text = "四层挑战完成　　" + Bindings.hint("interact") + " 返回标题"
