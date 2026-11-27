extends Node2D
## 将多个实时插槽、开关或印记合成一个本地输出。
@export var inputs: PackedStringArray
@export var output: StringName
@export_enum("全部", "任一") var condition := 0

func evaluate(room) -> void:
	var active := 0
	for key in inputs:
		if room.input_on(key):
			active += 1
	room.local[output] = active > 0 and (condition == 1 or active == inputs.size())
