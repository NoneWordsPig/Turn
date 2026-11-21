class_name TurnLevelMap
extends Resource
const Route = preload("res://scripts/rooms/route.gd")
const Recipe = preload("res://scripts/rooms/recipe.gd")
## 带有 Room 实例的 Level 场景。Routes 仅用于显式声明的特殊通道。
@export_file("*.tscn") var layout := ""
@export var recipes: Array[Recipe] = []
@export_file("*.tscn") var first_room := ""
@export var routes: Array[Route] = []

func route_for(room_path: String, exit_id: StringName) -> Resource:
	for route in routes:
		if route and route.source_room == room_path and route.exit_id == exit_id:
			return route
	return null
