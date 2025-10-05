extends Tag
class_name TagShowVisualElement


@export var element_name : String


func OnEntityReady():
	if entity_node is Card:
		entity_node.visual_elements[element_name].show()
