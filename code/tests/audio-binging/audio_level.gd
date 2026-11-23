extends "res://scripts/rooms/level_start.gd"

const ArtLibrary = preload("res://tests/art_binding/art_library.gd")

var art_library := ArtLibrary.new()
var surface_visits := {}
var inner_gates: Array[StaticBody2D] = []

@onready var audio = $Audio

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	super._ready()
	build_inner_gates()
	refresh_inner_gates()
	room_entered.connect(_record_surface_entry)
	for actor in [a, b]:
		actor.action_sound.connect(_on_action_sound.bind(actor))

func select_side(value: int, walked_across := false) -> void:
	var prior := side
	var prior_room = active
	super.select_side(value, walked_across)
	b.modulate = Color.WHITE
	if side == 1:
		surface_visits[active.scene_file_path] = true
	refresh_inner_gates()
	if prior != side or prior_room != active:
		audio.clear_loops()
	if prior != side:
		audio.play("character/control_handoff/to_inner" if side == 2 else "character/control_handoff/to_outer")

func _record_surface_entry(actor: CharacterBody2D, _previous: Node2D, destination: Node2D) -> void:
	if actor == a and not surface_visits.has(destination.scene_file_path):
		surface_visits[destination.scene_file_path] = true
		refresh_inner_gates()

func allows_travel(actor: Node2D, destination: String) -> bool:
	return actor == a or surface_visits.has(destination)

func build_inner_gates() -> void:
	for index in rooms.size():
		var first = rooms[index]
		var bounds_a := Rect2(first.to_global(first.bounds.position), first.bounds.size)
		for other_index in range(index + 1, rooms.size()):
			var second = rooms[other_index]
			var bounds_b := Rect2(second.to_global(second.bounds.position), second.bounds.size)
			var pair := [first.scene_file_path, second.scene_file_path]
			if is_equal_approx(bounds_a.end.x, bounds_b.position.x) or is_equal_approx(bounds_b.end.x, bounds_a.position.x):
				var top := maxf(bounds_a.position.y, bounds_b.position.y)
				var bottom := minf(bounds_a.end.y, bounds_b.end.y)
				if bottom > top:
					add_inner_gate(pair, Vector2(maxf(bounds_a.position.x, bounds_b.position.x), (top + bottom) * 0.5), Vector2(4, bottom - top))
			elif is_equal_approx(bounds_a.end.y, bounds_b.position.y) or is_equal_approx(bounds_b.end.y, bounds_a.position.y):
				var left := maxf(bounds_a.position.x, bounds_b.position.x)
				var right := minf(bounds_a.end.x, bounds_b.end.x)
				if right > left:
					add_inner_gate(pair, Vector2((left + right) * 0.5, maxf(bounds_a.position.y, bounds_b.position.y)), Vector2(right - left, 4))

func add_inner_gate(pair: Array, center: Vector2, size: Vector2) -> void:
	var gate := StaticBody2D.new()
	gate.collision_layer = 2
	gate.collision_mask = 0
	gate.set_meta(&"rooms", pair)
	var shape := RectangleShape2D.new()
	shape.size = size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	gate.add_child(collision)
	# Draw two pixels on either side so the closure is visible through both room masks.
	var marker := Line2D.new()
	var span := Vector2(0, size.y * 0.40) if size.y > size.x else Vector2(size.x * 0.40, 0)
	marker.points = PackedVector2Array([-span, span])
	marker.width = 4
	marker.default_color = Color(0.66, 0.48, 0.88, 0.72)
	gate.add_child(marker)
	add_child(gate)
	gate.global_position = center
	inner_gates.append(gate)

func refresh_inner_gates() -> void:
	for gate in inner_gates:
		var pair: Array = gate.get_meta(&"rooms")
		var locked := not (surface_visits.has(pair[0]) and surface_visits.has(pair[1]))
		gate.get_child(0).set_deferred("disabled", not locked)
		gate.visible = locked and side == 2

func _on_action_sound(event_id: String, actor: Node2D) -> void:
	if actor == active.player:
		audio.play(event_id, actor)

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("reset_level"):
		audio.stop_all()
	super._physics_process(delta)
