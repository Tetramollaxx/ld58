extends Area2D
class_name CardArea

@export var MaxSize: int = 6

@export var CanGive : bool = true
@export var CanTake : bool = true

@export var PushFront : bool = false
@export var AutoOrderCards : bool = true

var Cards: Array[Card] = []
var last_dragging_card: Card

@export var max_fan_angle: float = 30.0:
	set(value):
		max_fan_angle = value
		UpdateCards()

@export var card_spacing: float = 100.0:
	set(value):
		card_spacing = value
		UpdateCards()

@export var curve_y: float = 0.6:
	set(value):
		curve_y = value
		UpdateCards()

@export var tween_time: float = 0.25:
	set(value):
		tween_time = value
		UpdateCards()

var block_card_rotation: bool = false

signal add_card(c : Card)


func _process(_delta: float) -> void:
	if G.main.DraggingCard == null and last_dragging_card != null:
		for c in get_overlapping_areas():
			if c == last_dragging_card:
				AddCard(c)
	last_dragging_card = G.main.DraggingCard
	

func AddCard(card: Card) -> void:
	if !CanAddCard():# and card.cardArea != self:
		return
	
	if !card.CanBeGived:
		return
	if card.cardArea:
		if !card.cardArea.CanGive:
			return
		card.cardArea.Cards.erase(card)
		card.cardArea.UpdateCards()

	if PushFront:
		Cards.push_front(card)
	else:
		Cards.append(card)
	card.cardArea = self
	
	add_card.emit(card)

	UpdateCards()


func FreeCards(play_anim : bool = true) -> void:
	var to_delete: Array[Card] = Cards.duplicate()
	for card in to_delete:
		DelCard(card, false)
	for card in to_delete:
		await card.DelCard(play_anim)
	UpdateCards()


func DelCard(card: Variant, _update : bool = true) -> void:
	card.cardArea = null
	Cards.erase(card)
	if _update:
		UpdateCards()


func CanAddCard() -> bool:
	return Cards.size() < MaxSize and CanTake


func UpdateCards() -> void:
	var n := Cards.size()
	if n <= 0:
		return

	var start_angle := 0.0
	var angle_step := 0.0

	if n > 1:
		start_angle = -max_fan_angle / 2.0
		angle_step = max_fan_angle / float(n - 1)

	var total_width := (n - 1) * card_spacing
	var center_offset := total_width / 2.0

	for i in range(n):
		var card := Cards[i]

		if card == null:
			Cards.erase(card)
			continue
		
		card.old_rot = 0

		var angle := start_angle + angle_step * i
		var x: float = i * card_spacing - center_offset
		var y: float = abs(angle) * curve_y
		var world_pos := global_position + Vector2(x, y)#to_global(Vector2(x, y))
		

		card.global_position = world_pos
		card.OriginPos = world_pos

		if AutoOrderCards:
			card.graphics.z_index = i
		
		if n > 1 and !block_card_rotation:
			var tween := get_tree().create_tween()
			tween.set_ease(Tween.EASE_IN_OUT)
			tween.set_trans(Tween.TRANS_QUAD)
			tween.tween_property(card.graphics, "rotation_degrees", angle, tween_time  * G.TimeScale)
		else:
			card.graphics.rotation_degrees = 0
