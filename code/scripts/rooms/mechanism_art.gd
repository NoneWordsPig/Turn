extends AnimatedSprite2D

var device: String
var resting: StringName
var voice := AudioStreamPlayer2D.new()

static func attach(owner_node: Node2D, family: String, center := Vector2.ZERO):
	var world := "lab"
	var ancestor := owner_node.get_parent()
	while ancestor:
		if ancestor.name == &"Inner":
			world = "inner"
			break
		if ancestor.has_method("world_of"):
			world = ancestor.surface_skin
			break
		ancestor = ancestor.get_parent()
	var skin = new()
	skin.name = "MechanismArt"
	skin.device = family
	skin.sprite_frames = load("res://assets/art/mechanisms/%s_%s.tres" % [family, world])
	skin.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	skin.position = center
	owner_node.add_child(skin)
	return skin

func _ready() -> void:
	add_child(voice)
	voice.volume_db = -9
	voice.max_distance = 700
	animation_finished.connect(func():
		if animation != resting:
			play(resting)
	)

func show_state(target: StringName, transition: StringName = &"", cue := "") -> void:
	if resting == target:
		return
	var initialized := not resting.is_empty()
	resting = target
	play(transition if initialized and not transition.is_empty() else target)
	if initialized and not cue.is_empty() and is_visible_in_tree():
		voice.stream = load("res://assets/audio/sfx/mechanisms/%s/cue.wav" % cue)
		voice.play()
