extends "res://scripts/rooms/level_start.gd"

@export_enum("生活区", "实验区", "仓库区", "异变实验区") var chapter := 0
const SEQUENCES := [
	[["living", "培养程序完成。独立护理回路仍在供电。"], ["living", "十天后，许衡睁开眼。门框旁的绿萝还活着。"]],
	[["memories/03_k14_survey", "巡天七号曾在 K-14 记下一次微弱的回声。"], ["memories/07_suspended_probe", "表侧的探针悬在半空，里侧的探针却已经触底。"]],
	[["memories/03_hydraulic_clamp", "老周锁死货轨。在另一侧，沈彻再也推不动锚点。"], ["memories/08_blank_identity", "暗号和手艺都对。危机来时，两人却作出了对方的选择。身份栏空着。"]],
	[["memories/05_network_return", "03:00:06。三百六十个节点把同一束回波送回标定台。"], ["memories/12_independent_lamp", "苏晴留下的独立护理回路，始终亮着一盏绿灯。"]],
	[["dock", "货轨停稳。茶水间的门闩终于安静下来。两侧的脚步在登艇口重合。"], ["dock", "出舱复核：已完成。记录人：许衡。\n我与我周旋久，宁作我。"]]
]
var scene_index := -1
var still := 0
var remaining := 0.0
var departed := false

func _ready() -> void:
	super()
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
	still = 0
	get_tree().paused = true
	$Memory.show()
	show_still()

func show_still() -> void:
	var shot: Array = SEQUENCES[scene_index][still]
	$Memory/Image.texture = load("res://assets/art/story/%s.png" % shot[0])
	$Memory/Caption.text = shot[1]
	$Memory/Skip.text = Bindings.hint("skip_cutscene") + " 跳过"
	remaining = 4.8

func _process(delta: float) -> void:
	if scene_index < 0:
		return
	remaining -= delta
	if Input.is_action_just_pressed("skip_cutscene"):
		end_film()
	elif remaining <= 0:
		still += 1
		if still == SEQUENCES[scene_index].size():
			end_film()
		else:
			show_still()

func end_film() -> void:
	var index := scene_index
	scene_index = -1
	$Memory.hide()
	get_tree().paused = false
	if index == 4:
		get_node("/root/GameSession").return_to_title()
	elif index > 0:
		active.change_room(map.next_floor, &"Start", false)

func _exit_tree() -> void:
	if scene_index >= 0:
		get_tree().paused = false
	super()
