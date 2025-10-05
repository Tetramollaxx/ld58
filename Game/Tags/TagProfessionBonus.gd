extends Tag
class_name TagProfessionBonus


@export var profession : TagCardProfession.Professions

@export var ValueToAdd : int
@export var ValueScale : float = 1.0

enum TargetValues {
	WORTH,
	AGE
}

@export var Target : TargetValues


func OnPlayPressed(card : Card):
	
	
	if card != entity_node:
		return
	
	
	if (entity_node as Card).cardArea != G.main.playing_area:
		return
	
	for c in G.main.playing_area.Cards:
		if c == entity_node:
			continue
			
		#entity_node.animation_finish_orride = true
		
		var tag = c.data.GetTagByType(TagCardProfession)
		
		if tag.profession == profession:
			
			match Target:
				TargetValues.WORTH:
					var worth_tag : TagCardWorth = c.data.GetTagByType(TagCardWorth)
					worth_tag.card_worth += ValueToAdd
					@warning_ignore("narrowing_conversion")
					worth_tag.card_worth *= ValueScale
				TargetValues.AGE:
					var age_tag : TagCardAge = c.data.GetTagByType(TagCardAge)
					age_tag.Age += ValueToAdd
					@warning_ignore("narrowing_conversion")
					age_tag.Age *= ValueScale
			if ValueToAdd > 0:
				G.main.VFXMoveText("+" + str(ValueToAdd), c.global_position - Vector2(0,200), c.global_position, 0.8)
			elif ValueToAdd < 0:
				G.main.VFXMoveText(str(ValueToAdd),  c.global_position - Vector2(0,200), c.global_position, 0.8)
			
			if ValueScale != 1.0:
				G.main.VFXMoveText("x" + str(int(ValueScale)), c.global_position - Vector2(0,200), c.global_position, 0.8)
	#entity_node.animation_finished.emit()
			
