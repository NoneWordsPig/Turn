extends "res://scripts/rooms/level_start.gd"

const ArtLibrary = preload("res://tests/art_binding/art_library.gd")

var art_library := ArtLibrary.new()

@onready var audio = $Audio

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	super._ready()
	for actor in [a, b]:
		actor.action_sound.connect(_on_action_sound.bind(actor))

func select_side(value: int, walked_across := false) -> void:
	var prior := side
	var prior_room = active
	super.select_side(value, walked_across)
	if prior != side or prior_room != active:
		audio.clear_loops()
	if prior != side:
		audio.play("character/control_handoff/to_inner" if side == 2 else "character/control_handoff/to_outer")

func _on_action_sound(event_id: String, gain_db: float, actor: Node2D) -> void:
	if actor == active.player:
		audio.play(event_id, actor, event_id.begins_with("character/dashing/"), gain_db)

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("reset_level"):
		audio.stop_all()
	super._physics_process(delta)
