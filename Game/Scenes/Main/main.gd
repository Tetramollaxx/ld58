extends Node2D
class_name Main

var DraggingCard : Card

@onready var playing_area: CardArea = %PlayingArea
@onready var hand: CardArea = %Hand
@onready var progress_bar: ProgressBar = %ProgressBar



var TotalWorth : int = 0:
	set(v):
		TotalWorth = v
		%ProgressLabel.text = "[wave amp=4]total [color=gold]" + str(TotalWorth) + "/" + str(GoalWorth) +"[/color] worth"
		%ProgressBar.value = v
var GoalWorth : int = 10:
	set(v):
		GoalWorth = v
		%ProgressBar.max_value = v

signal player_input


func _ready():
	G.main = self
	
	TotalWorth = 5
	GoalWorth = 10 * (G.RoundCount + 1)
	
	if G.ShowTutorial:
		Tutorial()
	else:
		MoveTables(763.145)
		AddRandomCard()
		AddRandomCard()
		AddRandomCard()
		AddRandomCard()

func _process(_delta: float) -> void:
	if DraggingCard:
		DraggingCard.global_position = G.cursor.global_position
	


func AddRandomCard():
	AddCard(G.PlayerDeck.pick_random(), hand, Vector2(0,1450))

func AddCard(path : String, area : CardArea, pos : Vector2):
	var res : EntityData = CMS.load_resource(path)
	#res = res.duplicate_deep(Resource.DEEP_DUPLICATE_ALL)
	
	var card : Card = load("res://Game/Scenes/BaseCard/card.tscn").instantiate()
	
	card.data = res
	card.data_path = path
	
	card.global_position = pos
	%CardsContainer.add_child(card)
	
	area.AddCard(card)


func CreateDeck(area : CardArea):
	for c in G.PlayerDeck:
		AddCard(c, area, Vector2(0,1450))


func Tutorial():
	G.PlayerCanInput = false
	%Tutorial.show()
	%TutorialPlayer.play("Tutorial1")
	await %TutorialPlayer.animation_finished
	await player_input
	%TutorialPlayer.play("Tutorial2")
	await %TutorialPlayer.animation_finished
	
	await ShowDialogue("[wave][color=firebrick]if you want to live, bring me other people or you will face the same fate as your friends...", 1)
	await ShowDialogue("[wave][color=firebrick]I love collecting people in jars... Some are good, some not - their worth always differs", 1)
	
	await MoveTables(763.145)
	
	await ShowDialogue("Steal me people worth 50 in total!", 1)
	
	AddRandomCard()
	AddRandomCard()
	AddRandomCard()
	AddRandomCard()
	
	await G.Await(2)
	
	
	
	%TutorialPlayer.play("Tutorial3")
	
	
	await %TutorialPlayer.animation_finished
	
	G.PlayerCanInput = true
	await playing_area.add_card
	
	%Tutorial.hide()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if not (event.button_index == 4 or event.button_index == 5):
			player_input.emit()


var is_moving_tables: bool = false
func MoveTables(posy : float):
	if is_moving_tables:
		return
	is_moving_tables = true
	
	_shake_tables()
	var t :Tween = G.NewTween().set_ease(Tween.EASE_OUT).set_parallel(true)
	
	t.tween_property(%TableContainer, "position:y", posy, 0.4)
	
	_update_area()
	await t.finished
	
	is_moving_tables = false


func _shake_tables():
	while is_moving_tables:
		%TableContainer.position.x = randf_range(945, 965)
		await get_tree().process_frame
	%TableContainer.position.x = 960


func _update_area():
	while is_moving_tables:
		hand.UpdateCards()
		playing_area.UpdateCards()
		await get_tree().process_frame


var is_dialogue_visible : bool
func ShowDialogue(text : String, anim_time : float, life_time : float = -1):
	if is_dialogue_visible:
		return
	is_dialogue_visible = true
	%DialogueText.visible_ratio = 0.0
	%DialogueText.text = text
	var t : Tween = G.NewTween()
	t.tween_property(%DialogueText, "visible_ratio", 1.0, anim_time)
	await t.finished
	if life_time == -1:
		await player_input
	else:
		await G.Await(life_time)
	
	%DialogueText.visible_ratio = 0.0
	is_dialogue_visible = false


var is_moving_text : bool = false
func VFXMoveText(text : String, from : Vector2, to : Vector2, time : float):
	if is_moving_text:
		return
	is_moving_text = true
	%MoveText.text = text
	%MoveText.modulate = Color.TRANSPARENT
	%MoveText.global_position = from
	var t : Tween = G.NewTween().set_parallel(true).set_trans(Tween.TRANS_BACK)
	t.tween_property(%MoveText, "modulate", Color.WHITE, time/5)
	t.tween_property(%MoveText, "global_position", to, time)
	await t.finished
	t = G.NewTween()
	t.tween_property(%MoveText, "modulate", Color.TRANSPARENT, time/5)
	await t.finished
	is_moving_text = false


func _on_play_button_pressed() -> void:
	
	if playing_area.Cards.size() <= 0:
		return
	
	G.PlayerCanInput = false
	%PlayButton.disabled = true
	%DeckButton.disabled = true
	
	for c in playing_area.Cards:
		await c.VFXCardJump()
		Interactions.call_implementers("OnCardPlayed", c)
		await G.Await(1)
	
	await playing_area.FreeCards()
	
	G.PlayerCanInput = true
	
	var to_add : int = 4 - hand.Cards.size()
	for i in to_add:
		AddRandomCard()
	
	if TotalWorth >= GoalWorth:
		MoveTables(1600)
		GameWin()
		return
	
	%PlayButton.disabled = false
	%DeckButton.disabled = false


func GameWin():
	%GameWinScreen.show()
	
	%Hand.CanTake = false
	%PlayingArea.CanTake = false
	
	%NewCards.CanTake = true
	%NewCards.CanGive = true
	
	%NewChoosed.CanGive = true
	%NewChoosed.CanTake = true
	CreateDeck(%NewCards)
	_check_continue_button()
	


func _check_continue_button():
	while !continue_pressed:
		
		if %NewChoosed.Cards.size() < 1:
			%ContinueButton.disabled = true
		else:
			%ContinueButton.disabled = false
		
		await get_tree().process_frame

var continue_pressed : bool = false
func _on_continue_button_pressed() -> void:
	if continue_pressed:
		return
	G.AddToDeck(%NewChoosed.Cards[0].data_path)
	continue_pressed = true
	G.RoundCount +=1
	
	await G.Await(0.2)
	await (%NewChoosed.Cards[0] as Card).VFXCardJump()
	await G.Await(0.1)
	%SceneTransitionPlayer.play_backwards("Intro")
	
	await G.Await(1.0)
	for c in %CardsContainer.get_children():
		c.graphics.global_position.x = 100000
	%NewChoosed.FreeCards()
	%NewCards.FreeCards()
	%GameWinScreen.hide()
	
	
	%SceneTransitionPlayer.play("Intro")
	
	await %SceneTransitionPlayer.animation_finished
	
	%TutorialPlayer.play("Tutorial4")
	await %TutorialPlayer.animation_finished
	if G.ShowTutorial:
		await ShowDialogue("I saw you took a new card...", 1)
		await ShowDialogue("It's not that simple, I require 1 card from you", 1)
	
	CreateDeck(%DeckDeleteShow)
	


func _on_selected_to_delete_add_card(_c: Card) -> void:
	
	G.DelFromDeck(_c.data_path)
	
	await G.Await(0.4)
	
	%SceneTransitionPlayer.play_backwards("Intro")
	await %SceneTransitionPlayer.animation_finished
	
	G.ShowTutorial = false
	get_tree().reload_current_scene()
