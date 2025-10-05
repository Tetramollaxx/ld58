extends Tag
class_name TagCardWorth


@export var card_worth : int :
	set(v):
		card_worth = v
		if entity_node is Card:
			entity_node.fg.self_modulate.b -= card_worth / 5.0


func OnEntityReady():
		if entity_node is Card:
			entity_node.fg.self_modulate.b -= card_worth / 5.0

func OnCardPlayed(card : Card):
	if card == entity_node:
		if card_worth > 0:
			await G.main.VFXMoveText("+" + str(card_worth), entity_node.global_position, G.main.progress_bar.global_position + Vector2(200,0), 0.8)
		G.main.TotalWorth += card_worth
	if !entity_node.animation_finish_orride:
		entity_node.animation_finished.emit()
