class_name TurnRoute
extends Resource
## 编辑器中的一条有向连接。出口使用场景节点名。
@export_file("*.tscn") var source_room := ""
@export var exit_id: StringName
@export_file("*.tscn") var target_room := ""
@export var entry: StringName = &"Start"
@export var required_flag: StringName
## 目标为 Level 入口场景时打开。该场景将建立一份新的进度。
@export var next_level := false
@export_enum("瞬切", "淡入淡出") var transition := 1
