extends Tag
class_name TagAdjacentCardsBonus

@export var worth_to_add : int

@export var make_negative_randomly : bool

func OnPlayPressed(card : Card):
	
	
	if make_negative_randomly and randf() < 0.5:
		worth_to_add = worth_to_add * -1
	
	
	if card != entity_node:
		return
	
	if (entity_node as Card).cardArea != G.main.playing_area:
		return
	
	var index : int
	
	var cards = G.main.playing_area.Cards
	
	for c in cards.size():
		if cards[c] == entity_node:
			index = c
	
	if index + 1 < cards.size():
		var adjacent : Card = cards[index + 1]
		adjacent.data.GetTagByType(TagCardWorth).card_worth += worth_to_add
		if worth_to_add > 0:
			G.main.VFXMoveText("+" + str(worth_to_add), adjacent.global_position - Vector2(0,200), adjacent.global_position, 0.8)
		elif worth_to_add < 0:
			G.main.VFXMoveText(str(worth_to_add),  adjacent.global_position - Vector2(0,200), adjacent.global_position, 0.8)
	if index - 1 >= 0:
		var adjacent : Card = cards[index - 1]
		adjacent.data.GetTagByType(TagCardWorth).card_worth += worth_to_add
		if worth_to_add > 0:
			G.main.VFXMoveText("+" + str(worth_to_add), adjacent.global_position - Vector2(0,200), adjacent.global_position, 0.8)
		elif worth_to_add < 0:
			G.main.VFXMoveText(str(worth_to_add),  adjacent.global_position - Vector2(0,200), adjacent.global_position, 0.8)
