extends Tag
class_name TagCardProfession


enum Professions {OfficeWorker, Surgeon, NoProfession, Builder}
var ProfessionNames : Array = ["Office", "Surgeon", "Unemployed", "Builder"]

@export var profession : Professions:
	set(v):
		profession = v
		_update()

@warning_ignore("shadowed_global_identifier")
@export var randomize : bool = false

func OnEntityReady():
	
	if randomize:
		@warning_ignore("int_as_enum_without_cast")
		profession = randi() % ProfessionNames.size()
	
	
	_update()


func _update():
	if entity_node is Card:
		match profession:
			Professions.OfficeWorker:
				entity_node.visual_elements["OfficeWorkerClothes"].show()
			Professions.Surgeon:
				entity_node.visual_elements["SurgeonClothes"].show()
			Professions.Builder:
				entity_node.visual_elements["BuilderClothes"].show()
			Professions.NoProfession:
				entity_node.visual_elements["SurgeonClothes"].hide()
				entity_node.visual_elements["OfficeWorkerClothes"].hide()
				entity_node.visual_elements["BuilderClothes"].hide()
				
