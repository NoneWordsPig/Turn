extends Node2D

@export var output: StringName

func evaluate(room) -> void:
	if room.run.map:
		for recipe in room.run.map.recipes:
			if recipe.output == output:
				$Label.text = "%d / %d" % [recipe.count(room.flags), recipe.target()]
				return
	$Label.text = "未配置收集规则"
