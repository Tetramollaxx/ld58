extends Node2D
class_name Main

var DraggingCard : Card



signal player_input


func _ready():
	G.main = self
	Tutorial()

func _process(_delta: float) -> void:
	if DraggingCard:
		DraggingCard.global_position = G.cursor.global_position
	

func Tutorial():
	%Tutorial.show()
	%TutorialPlayer.play("Tutorial1")
	await %TutorialPlayer.animation_finished
	await player_input
	%TutorialPlayer.play("Tutorial2")
	await %TutorialPlayer.animation_finished
	
	await ShowDialogue("if you want to live, bring me other people or you will face the same fate as your friends...", 1)
	
	%Tutorial.hide()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		player_input.emit()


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
