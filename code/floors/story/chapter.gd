extends "res://scripts/rooms/level_start.gd"

@export_enum("生活区", "实验区", "仓库区", "异变实验区") var chapter := 0
var scene_index := -1
var departed := false

func _ready() -> void:
	super()
	$Memory.finished.connect(end_film)
	if chapter == 0 and get_tree().get_meta("story_opening", false):
		get_tree().remove_meta("story_opening")
		begin_film(0)

func select_side(value: int, walked_across := false) -> void:
	if chapter == 0 and value == 2 and not departed:
		departed = true
		residents[b] = residents[a]
		b.global_position = a.global_position
		previous_positions[b] = b.global_position
		b.reset_motion()
	super(value, walked_across)
	a.z_index = 2 if value == 1 else 1
	b.z_index = 2 if value == 2 else 1
	for room in rooms:
		room.get_node("Backdrop").modulate = Color("#9090ba") if value == 2 else Color.WHITE

func track(actor) -> void:
	if actor.controlled:
		super(actor)
		return
	# A released dash or a moving sled must not initiate a second room transition.
	var room = residents[actor]
	var local_pos: Vector2 = room.to_local(actor.global_position)
	var margin: float = actor.collider.shape.size.x * 0.5 + 1.0
	local_pos.x = clampf(local_pos.x, room.bounds.position.x + margin, room.bounds.end.x - margin)
	actor.global_position = room.to_global(local_pos)
	if local_pos.y > minf(room.fall_y(), room.bounds.end.y):
		room.respawn(actor)
	previous_positions[actor] = actor.global_position

func arrive_via_entry(actor, destination: Node2D, entry: Node) -> void:
	super(actor, destination, entry)
	place_at_entry(b if actor == a else a, destination, entry)

func _on_room_entered(actor: CharacterBody2D, previous: Node2D, destination: Node2D) -> void:
	var companion = b if actor == a else a
	var from_west := previous.global_position.x < destination.global_position.x
	var entry := "West" if from_west else "East"
	place_at_entry(companion, destination, destination.get_node("Entries/" + entry))
	# The common tracker detects the leading edge. Finish crossing before another handoff.
	var margin: float = actor.get_node("CollisionShape2D").shape.size.x * 0.5 + 1.0
	var local_pos := destination.to_local(actor.global_position)
	local_pos.x = clampf(local_pos.x, destination.bounds.position.x + margin, destination.bounds.end.x - margin)
	actor.global_position = destination.to_global(local_pos)
	previous_positions[actor] = actor.global_position
	super(actor, previous, destination)

func begin_film(index: int) -> void:
	if scene_index >= 0:
		return
	scene_index = index
	get_tree().paused = true
	$Memory.play(index)

func end_film(index: int) -> void:
	scene_index = -1
	get_tree().paused = false
	if index == 4:
		get_node("/root/GameSession").return_to_title()
	elif index > 0:
		active.change_room(map.next_floor, &"Start", false)

func _exit_tree() -> void:
	if scene_index >= 0:
		get_tree().paused = false
	super()
