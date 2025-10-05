extends Node2D
class_name Main

var DraggingCard : Card

@onready var playing_area: CardArea = %PlayingArea
@onready var hand: CardArea = %Hand
@onready var progress_bar: ProgressBar = %ProgressBar


var turn_count : int = 0


var TotalWorth : int = 0:
	set(v):
		TotalWorth = v
		%ProgressLabel.text = "[wave amp=4]total [color=gold]" + str(TotalWorth) + "/" + str(GoalWorth) +"[/color] worth"
		%ProgressBar.value = v
var GoalWorth : int = 10:
	set(v):
		GoalWorth = v
		%ProgressBar.max_value = v
		%ProgressLabel.text = "[wave amp=4]total [color=gold]" + str(TotalWorth) + "/" + str(GoalWorth) +"[/color] worth"

signal player_input


func _ready():
	G.main = self
	
	#%RoundsLabel.text = "
	
	%RoundsLabel.modulate = Color.GOLD
	
	TotalWorth = 0
	GoalWorth = 7 * (G.RoundCount + 1)
	if G.ShowTutorial:
		GoalWorth = 10
	
	%SceneTransitionPlayer.play("Intro")
	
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
	AddCard(G.PlayerDeck.pick_random(), hand, Vector2(300,1100))

func AddCard(path : String, area : CardArea, pos : Vector2):
	var res : EntityData = CMS.load_resource(path)
	#res = res.duplicate_deep(Resource.DEEP_DUPLICATE_ALL)
	
	var card : Card = load("res://Game/Scenes/BaseCard/card.tscn").instantiate()
	
	card.data = res
	card.data_path = path
	
	card.global_position = pos
	%CardsContainer.add_child(card)
	
	area.AddCard(card)
	
	return card


func CreateDeck(area : CardArea):
	for c in G.PlayerDeck:
		var card = AddCard(c, area, Vector2(1920.0/2.0,1080.0/2.0))
		if card.data_path == "res://Game/Cards/OrdinaryPerson.tres":
			var tag : TagCardProfession = card.data.GetTagByType(TagCardProfession)
			tag.randomize = false
			tag.profession = TagCardProfession.Professions.NoProfession
				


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
	
	await ShowDialogue("[color=red]Steal me people worth 10 in total!", 1)
	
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
		if not %TableMovingSFX.playing:
			%TableMovingSFX.play()
		%TableContainer.position.x = randf_range(945, 965)
		await get_tree().process_frame
	%TableContainer.position.x = 960


func _update_area():
	while is_moving_tables:
		hand.UpdateCards()
		playing_area.UpdateCards()
		await get_tree().process_frame

var is_dialogue_animating : bool
var is_dialogue_visible : bool
func ShowDialogue(text : String, anim_time : float, life_time : float = -1):
	if is_dialogue_visible:
		return
	is_dialogue_visible = true
	
	is_dialogue_animating = true
	%DialogueText.visible_ratio = 0.0
	%DialogueText.text = text
	var t : Tween = G.NewTween()
	_play_dialogue_sfx()
	t.tween_property(%DialogueText, "visible_ratio", 1.0, anim_time)
	await t.finished
	is_dialogue_animating = false
	if life_time == -1:
		await player_input
	else:
		await G.Await(life_time)
	
	%DialogueText.visible_ratio = 0.0
	is_dialogue_visible = false

func _play_dialogue_sfx():
	while is_dialogue_animating:
		
		if !%DialogueSfx.playing:
			%DialogueSfx.play()
		
		await get_tree().process_frame


func VFXMoveText(text : String, from : Vector2, to : Vector2, time : float):
	var inst: MoveText = load("res://Game/Scenes/MoveText/move_text.tscn").instantiate()
	
	add_child(inst)
	
	await inst.move_text(text ,from, to, time)


func _on_play_button_pressed() -> void:
	
	if playing_area.Cards.size() <= 0:
		return
	
	G.PlayerCanInput = false
	%PlayButton.disabled = true
	%DeckButton.disabled = true
	
	for c in playing_area.Cards:
		Interactions.call_implementers("OnPlayPressed", [c])
	
	await G.Await(0.5)
	
	for c in playing_area.Cards:
		await c.VFXCardJump()
		Interactions.call_implementers("OnCardPlayed", [c])
		await c.animation_finished
	
	await playing_area.FreeCards()
	
	G.PlayerCanInput = true
	
	if TotalWorth >= GoalWorth:
		MoveTables(1600)
		GameWin()
		return
	
	var to_add : int = 4 - hand.Cards.size()
	
	if turn_count > 2:
		GameOver()
	
	turn_count += 1
	
	%RoundsLabel.text = "[wave]Turn - " + str(turn_count) + "/3"
	if turn_count < 1:
		%RoundsLabel.modulate = Color.GOLD
	elif turn_count < 2:
		%RoundsLabel.modulate = Color.GOLDENROD
	elif turn_count < 3:
		%TurnFireFX.emitting = true
		%RoundsLabel.modulate = Color.DARK_RED
	
	for i in to_add:
		AddRandomCard()
		
		
	%PlayButton.disabled = false
	%DeckButton.disabled = false


func GameOver():
	G.PlayerCanInput = false
	
	await MoveTables(2000)
	
	var t : Tween = G.NewTween()
	t.tween_property(%Collector, "global_position:y", 114.9, 0.8)
	
	await t.finished
	
	await ShowDialogue("[wave][color=red]You've been stealing people for too long, your turns are over", 1)
	await ShowDialogue("[wave][color=red]It's time for you to become part of my collection...",1)
	
	%SceneTransitionPlayer.play_backwards("Intro")
	
	await ShowDialogue("Press to restart", 1)
	
	G.Restart()
	get_tree().reload_current_scene()


func GameWin():
	%Hand.CanTake = false
	%PlayingArea.CanTake = false
	
	await G.Await(0.5)
	%DeepWoosh.play()
	#%SceneTransitionPlayer.play_backwards("Intro")
	#
	#await %SceneTransitionPlayer.animation_finished
	#
	#%SceneTransitionPlayer.play("Intro")
	
	%TutorialPlayer.play("Tutorial4")
	await %TutorialPlayer.animation_finished
	
	
	
	# BEST CODE EVER !!!!!!!
	# BEST CODE EVER !!!!!!!
	# BEST CODE EVER !!!!!!!
	
	if G.ShowTutorial:
		#await ShowDialogue("I saw you took a new card...", 1)
		await ShowDialogue("[color=red]It's all not that simple, I require 1 card from your deck", 1)
	if G.RoundCount == 1:
		await ShowDialogue("[color=red]You don't fit in my collection... at all.", 1)
		await ShowDialogue("[color=red]But if you serve well, I might keep you whole.", 1)
	if G.RoundCount == 2:
		await ShowDialogue("[color=red]Pick better this time. I'm getting bored.", 1)
	if G.RoundCount == 3:
		await ShowDialogue("[color=red]You’ve seen their eyes. You know they see you too.", 1)
	if G.RoundCount == 4:
		await ShowDialogue("[color=red]One more...", 1)
	if G.RoundCount == 5:
		await ShowDialogue("[color=red]As promised... you're free.", 1)
		
		%SceneTransitionPlayer.play_backwards("Intro")
		
		await %SceneTransitionPlayer.animation_finished
		for c in %CardsContainer.get_children():
			c.DelCard(false)
		await ShowDialogue("[color=purple] THE END?", 1)
		
		%EndJar.show()
		
		await ShowDialogue("man in a glass jar", 1)
		await ShowDialogue("what can he do in such a situation", 1)
		await ShowDialogue(".........", 2)
		await ShowDialogue(".........", 5)
		await ShowDialogue(".........", 15)
		
		await ShowDialogue("you're trying. You wait for these dots to appear. But you won't get out", 1)
		
		await ShowDialogue(".........", 100)
		
		await ShowDialogue(".........", 1000)
		
		await ShowDialogue("0_0 this is the end !", 1)
		
		return
	# BEST CODE EVER !!!!!!!
	# BEST CODE EVER !!!!!!!
	# BEST CODE EVER !!!!!!!

	CreateDeck(%DeckDeleteShow)
	
	await card_deleted_from_deck
	#shit shhshshshh
	await %SceneTransitionPlayer.animation_finished
	
	%SceneTransitionPlayer.play("Intro")
	
	%Collector.global_position.y = -1000
	%ArmContainer.global_position.y = -10000
	
	for c in %CardsContainer.get_children():
		(c as Card).DelCard(false)
	
	%GameWinScreen.show()
	
	
	%NewCards.CanTake = true
	%NewCards.CanGive = true
	
	%NewChoosed.CanGive = true
	%NewChoosed.CanTake = true
	
	for i in 3:
		var path = G.AllCard.pick_random()
		var card = AddCard(path, %NewCards, Vector2(1920.0/2.0,1080.0/2.0))
		if path == "res://Game/Cards/OrdinaryPerson.tres":
			var t = card.data.GetTagByType(TagCardProfession)
			t.randomize = false
			t.profession = TagCardProfession.Professions.NoProfession
	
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
	
	G.ShowTutorial = false
	get_tree().reload_current_scene()
	
	

signal card_deleted_from_deck
func _on_selected_to_delete_add_card(_c: Card) -> void:
	
	%SceneTransitionPlayer.play_backwards("Intro")
	
	%SelectedToDelete.CanGive = false
	%SelectedToDelete.CanTake = false
	
	G.DelFromDeck(_c.data_path)
	card_deleted_from_deck.emit()
	
	await G.Await(0.4)
	
	#%SceneTransitionPlayer.play_backwards("Intro")
	#await %SceneTransitionPlayer.animation_finished
	


func _on_deck_button_pressed() -> void:
	
	%PlayButton.disabled = true
	
	var prev_pos = %TableContainer.position.y
	
	await MoveTables(2000)
	%DeckCloseButton.show()
	
	CreateDeck(%DeckShow)
	
	for c in %DeckShow.Cards:
		if c is Card:
			c.CanBeGived = false
	
	await %DeckCloseButton.pressed
	
	%DeckShow.FreeCards(false)
	%DeckCloseButton.hide()
	
	await MoveTables(prev_pos)
	
	%PlayButton.disabled = false
