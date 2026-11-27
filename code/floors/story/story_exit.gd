extends Node2D

@export var caption := "乘梯"
@export var required_flag: StringName
@export var locked_message := "请先检查门旁的记录。"
@export var reach := 48.0
@export var rendezvous := false

func use(room) -> void:
	if required_flag and not room.input_on(required_flag):
		room.tell(locked_message)
		return
	if rendezvous and room.b.global_position.distance_to(global_position) > 64:
		room.tell("里侧登艇灯仍在等候。让灵也来到登艇终端。")
		return
	if room.host:
		room.host.begin_film(room.host.chapter + 1)
	else:
		room.tell("请从楼层总图运行跨层剧情。")
