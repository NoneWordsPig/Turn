extends SceneTree

var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(value: bool, message: String) -> void:
	if value:
		print("PASS ", message)
	else:
		failures += 1
		push_error(message)

func ticks(count: int) -> void:
	for i in count:
		await physics_frame

func run() -> void:
	var actor = preload("res://components/Player.tscn").instantiate()
	var platform = preload("res://scenes/devices/FadingPlatform.tscn").instantiate()
	var floor_tile = preload("res://scenes/devices/FragileFloor.tscn").instantiate()
	var wall = preload("res://scenes/devices/FragileWall.tscn").instantiate()
	var stage := Node2D.new()
	root.add_child(stage)
	platform.position = Vector2(0, 100)
	platform.recovery_delay = 0.2
	floor_tile.position = Vector2(100, 100)
	wall.position = Vector2(250, 0)
	wall.size_in_tiles = Vector2i(1, 10)
	for body in [platform, floor_tile, wall, actor]:
		stage.add_child(body)
	for block in [platform, floor_tile]:
		actor.finished = false
		actor.reset_motion()
		actor.position = block.position + Vector2(16, -42)
		for i in 30:
			await ticks(1)
			if block.state == block.State.COUNTDOWN:
				break
		check(block.state == block.State.COUNTDOWN, "landing starts countdown " + str(block.name))
		actor.position.x += 400
		await ticks(26)
		check(not block.get_node("CollisionShape2D").disabled, "brief touch keeps collision until delay")
		await ticks(5)
		check(block.get_node("CollisionShape2D").disabled, "leaving early still breaks on time")
		actor.finished = true
		actor.position = block.position + Vector2(16, 8)
		await ticks(18)
		check(block.get_node("CollisionShape2D").disabled, "no solid reappears inside player")
		actor.position.x += 400
		await ticks(4)
		check(block.get_node("CollisionShape2D").disabled == (block == floor_tile), "only timed platform recovers")
	actor.finished = false
	actor.controlled = true
	actor.reset_motion()
	actor.position = Vector2(214, 45)
	Input.action_press("right")
	await ticks(18)
	check(actor.is_on_wall() and not wall.get_node("CollisionShape2D").disabled, "ordinary wall contact stays solid")
	actor.queued_dash = true
	await ticks(3)
	Input.action_release("right")
	check(wall.get_node("CollisionShape2D").disabled, "actual dash collision breaks wall")
	var first_frame: int = wall.art_column(0)
	await ticks(5)
	check(wall.remaining > 0 and wall.art_column(0) > first_frame, "wall continues animating after the dash opens the passage")
	floor_tile.restore()
	floor_tile.actor_contact(Vector2.UP, 0.0)
	check(floor_tile.art_column(0) == 4, "floor starts on its warning artwork")
	await ticks(27)
	check(floor_tile.art_column(0) in [8,9] and not floor_tile.get_node("CollisionShape2D").disabled, "collapse starts while the first two frames still support the player")
	await ticks(6)
	check(floor_tile.art_column(0) >= 10 and floor_tile.remaining > 0 and floor_tile.get_node("CollisionShape2D").disabled, "remaining collapse frames continue after floor collision releases")
	for block in [floor_tile, wall]:
		block.restore()
		check(not block.get_node("CollisionShape2D").disabled, "reset rebuilds broken block")
	quit(1 if failures else 0)
