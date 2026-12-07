class_name TurnLevelMap
extends Resource
const Route = preload("res://scripts/rooms/route.gd")
const Recipe = preload("res://scripts/rooms/recipe.gd")
## 带有 Room 实例的 Level 场景。Routes 仅用于显式声明的特殊通道。
@export_file("*.tscn") var layout := ""
@export var recipes: Array[Recipe] = []
@export_file("*.tscn") var first_room := ""
@export var routes: Array[Route] = []
## 本层所有 FloorDoor 默认进入的楼层总图。留空表示尚未连接。
@export_file("*.tscn") var next_floor := ""
## 第一层只用表侧。第二层可在作者放置的观测点取得全层标记后解锁。
@export_enum("自由切换", "仅表侧", "取得标记后") var world_switch := 0
@export var unlock_flag: StringName = &"observation"
## 关闭时，当前角色必须站稳才能交接控制。
@export var allow_air_turn := true
## 启用时，楼层校验器同时检查整格摆放、平台与实体地形重叠及超高机关。
@export var grid_rooms := false
## 剧情房中，未遇险的同伴可留在原处压板或值守。
@export var respawn_actor_only := false

func permits_turn(flags: Dictionary, actor: CharacterBody2D = null) -> bool:
	return (allow_air_turn or actor == null or actor.is_on_floor()) and (world_switch == 0 or (world_switch == 2 and flags.get(unlock_flag, false)))

func route_for(room_path: String, exit_id: StringName) -> Resource:
	for route in routes:
		if route and route.source_room == room_path and route.exit_id == exit_id:
			return route
	return null
