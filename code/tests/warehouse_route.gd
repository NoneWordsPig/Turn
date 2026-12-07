extends RefCounted
## Default visits both stores. --upper-store and --lower-store exercise the
## single-seal routes and the other two combinations of inspection tags.

var driver

func _init(playthrough) -> void:
	driver = playthrough

func location_x(x: float) -> float:
	return driver.chapter.active.global_position.x + x

func walk(x: float) -> void:
	await driver.go(location_x(x))

func hop(x: float) -> void:
	await driver.leap(location_x(x))

func use(x: float) -> void:
	await driver.use_at(location_x(x))

func travel(x: float, destination: String) -> void:
	await use(x)
	await driver.frames(85)
	expect_room(destination)

func expect_room(destination: String) -> void:
	driver.check(driver.chapter.active.name == StringName(destination), "arrive at " + destination)

func east(destination: String) -> void:
	await walk(driver.chapter.active.bounds.size.x + 46)
	expect_room(destination)

func has_flag(flag: String, expected := true) -> void:
	driver.check(driver.chapter.active.flag_on(flag) == expected, "%s = %s" % [flag,expected])

func run() -> void:
	await weigh_in()
	await rack_slot()
	await drop_chute()
	await berths()
	var args := OS.get_cmdline_user_args()
	if not args.has("--lower-store"):
		await skylight()
	if not args.has("--upper-store"):
		await hollow_rack()
	await east("Clearance")
	await clearance()
	await watch_posts()
	await sampling(not args.has("--lower-store"), not args.has("--upper-store"))
	await weigh_out()

func weigh_in() -> void:
	expect_room("WeighIn")
	await walk(317)
	await driver.turn()
	# Leave the box west of the plate and demonstrate the return trip first.
	await walk(188)
	await hop(278)
	await walk(349)
	await driver.frames(112)
	has_flag("weight")
	driver.check(driver.chapter.active.to_local(driver.chapter.a.global_position).y < 275, "first safe ride reaches the upper gallery")
	await walk(415)
	await driver.frames(112)
	has_flag("weight",false)
	await use(700)
	has_flag("signed",false)
	await walk(280)
	await hop(176)
	await walk(319)
	await hop(415)
	await use(700)
	has_flag("signed")
	await driver.turn()
	await driver.frames(110)
	await east("RackSlot")

func rack_slot() -> void:
	await driver.turn()
	await walk(681)
	await driver.turn()
	await walk(105)
	await hop(188)
	await walk(521)
	Input.action_press("jump")
	await driver.frames(17)
	await driver.tap("dash")
	Input.action_release("jump")
	await driver.frames(50)
	driver.check(driver.chapter.active.to_local(driver.actor().global_position).y > 420, "floor jump and dash cannot reach the rack")
	await walk(487)
	await driver.turn()
	await hop(769)
	await walk(582)
	await driver.turn()
	await hop(550)
	await hop(609)
	await east("DropChute")

func drop_chute() -> void:
	await walk(107)
	await hop(154)
	await hop(246)
	await hop(337)
	await hop(429)
	await hop(537)
	await driver.frames(85)
	driver.check(driver.chapter.active.to_local(driver.actor().global_position).y > 448, "unpowered chute drops onto the recovery floor")
	await driver.turn()
	await use(250)
	await driver.turn()
	await walk(463)
	Input.action_press("jump")
	await driver.frames(120)
	await walk(430)
	Input.action_release("jump")
	await driver.frames(30)
	await hop(537)
	await driver.frames(55)
	await use(710)
	has_flag("unbolt")
	await east("Berths")

func berths() -> void:
	await walk(287)
	await driver.turn()
	await driver.read_at(location_x(155), "老周的检修便签")
	await use(237)
	await driver.frames(120)
	await driver.turn()
	await walk(511)
	await driver.turn()
	await use(237)
	await driver.frames(120)
	await driver.turn()
	await use(610)
	has_flag("reviewed",false)

func skylight() -> void:
	await travel(701,"Skylight")
	has_flag("sky")
	has_flag("shutter_lit")
	await walk(330)
	has_flag("sky",false)
	has_flag("shutter_lit",false)
	await walk(597)
	has_flag("sky")
	has_flag("shutter_lit",false)
	await driver.turn()
	await walk(137)
	await hop(183)
	await walk(257)
	await hop(308)
	await walk(386)
	await hop(435)
	await use(547)
	has_flag("wh_optic_ok")
	await driver.turn()
	await travel(105,"Berths")
	has_flag("reviewed")

func hollow_rack() -> void:
	await travel(814,"HollowRack")
	await driver.turn()
	await walk(135)
	await hop(213)
	await walk(226)
	await hop(278)
	await walk(322)
	await hop(369)
	await walk(418)
	await hop(470)
	await use(496)
	await driver.turn()
	await walk(915)
	Input.action_press("jump")
	var climbed := false
	for i in 75:
		await driver.frames(1)
		climbed = climbed or driver.actor().figure_row == driver.actor().Motion.CLIMB
	driver.check(climbed, "rear ladder plays the climbing pose")
	await walk(839)
	Input.action_release("jump")
	await driver.frames(35)
	await walk(792)
	await driver.tap("dash")
	await driver.frames(18)
	await use(570)
	has_flag("wh_shell_ok")
	await walk(420)
	await driver.frames(35)
	await travel(65,"Berths")
	has_flag("reviewed")

func clearance() -> void:
	await driver.read_at(location_x(139), "烟盒背面的涂字")
	await driver.turn()
	await use(196)
	await driver.frames(320)
	has_flag("delivered")
	has_flag("unload",false)
	await driver.tap("reset")
	await driver.frames(20)
	has_flag("delivered",false)
	has_flag("desk_open")
	await driver.turn()
	await walk(181)
	await hop(254)
	await driver.turn()
	await use(196)
	await driver.frames(340)
	var car = driver.chapter.active.get_node("Surface/CargoCar")
	driver.check(car.distance > 100 and car.distance < 440, "occupied car stops at the clearance beam")
	has_flag("delivered",false)
	await driver.turn()
	await hop(543)
	await use(539)
	await driver.frames(170)
	has_flag("delivered")
	has_flag("unload")
	await walk(476)
	await driver.frames(35)
	await walk(744)
	await hop(791)
	await east("WatchPosts")

func watch_posts() -> void:
	await walk(137)
	await hop(195)
	await walk(257)
	await hop(330)
	has_flag("west_watch")
	await driver.read_at(location_x(330), "共感试验摘要")
	await driver.turn()
	await walk(412)
	await driver.turn()
	await walk(296)
	await driver.frames(110)
	var room = driver.chapter.active
	driver.check(room.to_local(driver.chapter.b.global_position).x < 160, "unattended wash guard returns B to the west pad")
	await walk(345)
	await driver.turn()
	await walk(485)
	await hop(542)
	await walk(580)
	await hop(639)
	await walk(675)
	await hop(755)
	has_flag("east_watch")
	await driver.turn()
	await east("Sampling")

func sampling(take_hanging: bool, take_bin: bool) -> void:
	if take_hanging:
		await hanging_tag()
	await driver.turn()
	if take_bin:
		await bin_tag()
	else:
		# The bin wall separates the aisle from the spring; cross its rim.
		await bin_rim()
		await walk(825)
	if not take_bin or not take_hanging:
		has_flag("wh_sampled",false)
		await rack_tag()
	has_flag("wh_sampled")
	if take_hanging:
		await driver.turn()
	await east("WeighOut")
	if not take_hanging:
		await driver.turn()

func hanging_tag() -> void:
	await walk(135)
	await hop(179)
	await hop(277)
	await walk(343)
	await driver.turn()
	await use(180)
	await driver.frames(120)
	await driver.turn()
	await hop(436)
	await use(443)
	has_flag("wh_sampled",false)

func bin_rim() -> void:
	await walk(230)
	await hop(275)
	await walk(322)
	await hop(372)
	await walk(428)
	await hop(469)

func bin_tag() -> void:
	await bin_rim()
	await walk(653)
	await driver.frames(35)
	await use(662)
	has_flag("wh_bin_tag")

func rack_tag() -> void:
	await walk(1088)
	await driver.frames(110)
	await use(1136)
	has_flag("wh_rack_tag")

func weigh_out() -> void:
	has_flag("may_clear",false)

	await driver.turn()
	await walk(318)
	await driver.turn()
	await walk(105)
	await hop(188)
	await walk(332)
	has_flag("loaded")
	await driver.frames(140)
	await driver.turn()
	await use(436)
	has_flag("weighed")
	has_flag("may_clear",false)
	await driver.turn()
	if OS.get_cmdline_user_args().has("--lower-store"):
		await recover_freight()
	else:
		await walk(533)
	has_flag("may_clear")
	var window = driver.chapter.active.get_node("Surface")
	driver.check(window.get_node("FiledReceipt").frame == 1 and window.get_node("WindowDial").frame == 0,
		"filed stamp remains visible beside a zeroed scale")
	await walk(505)
	await hop(564)
	await hop(618)
	await use(653)
	has_flag("wh_line_clear")
	await travel(784,"Warehouse_Resonance")
	has_flag("line_ready")

func recover_freight() -> void:
	await walk(878)
	Input.action_press("right")
	await driver.frames(24)
	Input.action_release("right")
	await driver.frames(5)
	await hop(909)
	await hop(949)
	await walk(985)
	await driver.frames(35)
	Input.action_press("crouch")
	await walk(595)
	Input.action_release("crouch")
	await driver.frames(8)
	await hop(507)
