extends "res://scripts/rooms/room.gd"

const CRATE_SETTLE_SECONDS := 0.10

@onready var crate = $Inner/Crate
@onready var pressure_plate = $Inner/Pad
@onready var gate_shape: CollisionShape2D = $Surface/Gate/CollisionShape2D
@onready var crate_art: AnimatedSprite2D = $Inner/Crate/Art
@onready var plate_art: AnimatedSprite2D = $Inner/Pad/Art
@onready var gate_art: AnimatedSprite2D = $Surface/Gate/Art
@onready var alignment: Node2D = $Alignment
@onready var readout: Label = $HUD/Readout
var last_crate_x: float
var crate_slide_left := 0.0
var plate_was_pressed := false
var show_alignment := false


func _ready() -> void:
	super._ready()
	$Inner/Crate/Box.hide()
	$Inner/Crate/Stripe.hide()
	$Inner/Pad/Pad.hide()
	$Inner/Pad/Label.hide()
	$Surface/Gate/Plate.hide()
	$Surface/Gate/Label.hide()
	last_crate_x = crate.position.x
	alignment.draw.connect(_draw_alignment)


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	var crate_moved := not is_equal_approx(last_crate_x, crate.position.x)
	last_crate_x = crate.position.x
	# Individual physics ticks can have no displacement during a continuous push.
	crate_slide_left = CRATE_SETTLE_SECONDS if crate_moved else maxf(0.0, crate_slide_left - delta)
	var crate_clip: StringName = &"sliding" if crate_slide_left > 0.0 else &"idle"
	if crate_art.animation != crate_clip:
		crate_art.play(crate_clip)

	var pressed: bool = pressure_plate.pressed
	if pressed != plate_was_pressed:
		plate_art.play(&"press" if pressed else &"release")
		plate_was_pressed = pressed
	elif not plate_art.is_playing():
		plate_art.animation = &"down" if pressed else &"up"

	# The real Door may stay open while a player is in its collision shape.
	gate_art.animation = &"open" if gate_shape.disabled else &"closed"
	var plate_state := "压住" if pressed else "弹起"
	var gate_state := "可通行" if gate_shape.disabled else "关闭"
	var overlay_state := "开" if show_alignment else "关"
	readout.text = "里侧压板 %s     表侧门 %s     V 对齐框 %s     R 重置\n表侧试走跑和台阶。Tab 到里侧，把箱子推上压板，再换回表侧试门。" % [
		plate_state, gate_state, overlay_state
	]
	if show_alignment:
		alignment.queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_V:
		show_alignment = not show_alignment
		alignment.queue_redraw()


func _draw_alignment() -> void:
	if not show_alignment:
		return

	var actor_shape: CollisionShape2D = player.get_node("CollisionShape2D")
	_draw_shape(actor_shape, Color("#9ce5ff"))
	var foot := alignment.to_local(actor_shape.global_position) + Vector2(0, 18)
	alignment.draw_line(foot - Vector2(16, 0), foot + Vector2(16, 0), Color("#ffe7a0"))
	if side == 2:
		_draw_shape(crate.get_node("CollisionShape2D"), Color("#a3f6c9"))
		_draw_shape(pressure_plate.get_node("CollisionShape2D"), Color("#ffd077"))
	elif not gate_shape.disabled:
		_draw_shape(gate_shape, Color("#ffd077"))


func _draw_shape(collision: CollisionShape2D, color: Color) -> void:
	var rectangle := collision.shape as RectangleShape2D
	var center := alignment.to_local(collision.global_position)
	alignment.draw_rect(Rect2(center - rectangle.size * 0.5, rectangle.size), color, false)
