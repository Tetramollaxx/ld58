extends Tag
class_name TagMultiplyNextCard


@export var Scale : float = 2.0
@export var Target : TargetValues

enum TargetValues {
	WORTH,
	AGE
}



func OnCardPlayed(card : Card):
	if card == entity_node:
		var next_card : Card
		var index : int = G.main.playing_area.Cards.find(card)
		
		if index + 1 < G.main.playing_area.Cards.size():
			next_card = G.main.playing_area.Cards[index + 1]
			
			entity_node.animation_finish_orride = true
			
			match Target:
				TargetValues.WORTH:
					next_card.data.GetTagByType(TagCardWorth).card_worth *= Scale
				TargetValues.AGE:
					next_card.data.GetTagByType(TagCardAge).Age *= Scale
			
			await G.main.VFXMoveText("x" + str(int(Scale)), entity_node.global_position, next_card.global_position, 0.8)
			
			entity_node.animation_finished.emit()
