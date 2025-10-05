extends Tag
class_name TagCardAge


@export var Age : int = 25:
	set(v):
		Age = v
		_update()


func OnEntityReady():
	_update()

func _update():
		if entity_node is Card:
			if Age < 30:
				entity_node.fg.scale = Age/13.0 * Vector2.ONE
			else:
				entity_node.fg.scale = (1.8 + 5/Age)* Vector2.ONE
			
			if Age > 50:
				entity_node.visual_elements["Beard"].show()
			else:
				entity_node.visual_elements["Beard"].hide()
