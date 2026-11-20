class_name TurnRecipe
extends Resource
## Level 级收集规则，在任一 Room 取得印记时计算。
@export var items: PackedStringArray
@export var output: StringName
@export_enum("集齐", "计数", "按序") var mode := 0
@export_range(1, 64) var needed := 1
@export_enum("忽略", "清空进度") var wrong_order := 0

func allows(flags: Dictionary, key: StringName) -> bool:
	if mode != 2 or not items.has(str(key)) or flags.get(key, false):
		return true
	for item in items:
		if not flags.get(item, false):
			if item == str(key):
				return true
			if wrong_order == 1:
				for id in items:
					flags.erase(id)
			return false
	return true

func count(flags: Dictionary) -> int:
	var total := 0
	for id in items:
		if flags.get(id, false):
			total += 1
	return total

func target() -> int:
	return needed if mode == 1 else items.size()
