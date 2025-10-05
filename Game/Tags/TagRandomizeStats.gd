extends Tag
class_name TagRandomizeStats


func OnPlayPressed(card : Card):
	if card != entity_node:
		return
		
	
	var tag_age : TagCardAge = entity_node.data.GetTagByType(TagCardAge)
	tag_age.Age = randi_range(13,75)
	var tag_profession : TagCardProfession = entity_node.data.GetTagByType(TagCardProfession)
	@warning_ignore("int_as_enum_without_cast")
	tag_profession.profession = randi() % tag_profession.ProfessionNames.size()
	var tag_worth : TagCardWorth = entity_node.data.GetTagByType(TagCardWorth)
	tag_worth.card_worth = randi() % 5 + 1
