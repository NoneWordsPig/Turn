extends Node2D
## 将多个实时插槽、开关或印记合成一个本地输出。
@export var inputs: PackedStringArray
@export var output: StringName
## 首次满足全部输入后保持，随房间复位清除。
@export var latch := false
@export_enum("全部", "任一", "至少指定数量") var condition := 0
@export_range(1, 32) var minimum_active := 2

func evaluate(room) -> void:
	var active := 0
	for key in inputs:
		if room.input_on(key):
			active += 1
	var needed := inputs.size()
	if condition == 1:
		needed = 1
	elif condition == 2:
		needed = minimum_active
	room.local[output] = active >= maxi(1, needed) or (latch and room.local.get(output, false))
