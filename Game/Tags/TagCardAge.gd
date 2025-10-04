extends Tag
class_name TagCardAge


@export var Age : int = 25:
	set(v):
		Age = v
		if entity_node is Card:
			entity_node.fg.scale = v/10.0 * Vector2.ONE

func OnEntityReady():
	Age = randi_range(10,30)
