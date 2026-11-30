extends Node2D

@export var output: StringName
@export var counter_art: Texture2D
var counter: Sprite2D

func _ready() -> void:
	if counter_art:
		counter = Sprite2D.new()
		counter.texture = counter_art
		counter.hframes = 3
		counter.position = Vector2(30, -6)
		counter.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(counter)
		$Label.hide()

func evaluate(room) -> void:
	if room.run.map:
		for recipe in room.run.map.recipes:
			if recipe.output == output:
				var total: int = recipe.count(room.flags)
				if counter:
					total = mini(total, recipe.target())
					counter.frame = mini(total, counter.hframes - 1)
				$Label.text = "%d / %d" % [total, recipe.target()]
				return
	$Label.text = "未配置收集规则"
