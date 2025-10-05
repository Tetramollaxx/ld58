extends Node
class_name Global

#game state
var TimeScale : float = 1.0

#locator
var main : Main
var cursor : Cursor

#player
var PlayerCanInput : bool = true

var ShowTutorial : bool = true

var RoundCount : int = 0

var PlayerDeck : Array[String] = [
	"res://Game/Cards/OrdinaryPerson.tres",
	"res://Game/Cards/OrdinaryPerson.tres",
	"res://Game/Cards/OrdinaryPerson.tres",
	"res://Game/Cards/OrdinaryPerson.tres",
	"res://Game/Cards/OrdinaryPerson.tres",
	##"res://Game/Cards/Magician.tres",
	##"res://Game/Cards/Magician.tres",
	#"res://Game/Cards/Magician.tres",
	##"res://Game/Cards/Surgeon.tres",
	#"res://Game/Cards/Surgeon.tres",
	##"res://Game/Cards/Surgeon.tres",
	##"res://Game/Cards/DoctorFan.tres",
	#"res://Game/Cards/DoctorFan.tres",
	##"res://Game/Cards/DoctorFan.tres",
]

var AllCard : Array[String] = []


func Restart():
	PlayerDeck = [
	"res://Game/Cards/OrdinaryPerson.tres",
	"res://Game/Cards/OrdinaryPerson.tres",
	"res://Game/Cards/OrdinaryPerson.tres",
	"res://Game/Cards/OrdinaryPerson.tres",
	"res://Game/Cards/OrdinaryPerson.tres",
	]
	
	PlayerCanInput = true
	RoundCount = 0

func _ready() -> void:
	AllCard = CMS.get_resources_in_directory("res://Game/Cards/")


func Await(time : float):
	await get_tree().create_timer(time * TimeScale).timeout
	return


func NewTween():
	if get_tree() == null:
		push_error("NO TREE FOR TWEEN!!!")
		return null
	var t : Tween = get_tree().create_tween().set_speed_scale(TimeScale)
	#_kill_on_end(t)
	return t


func DelFromDeck(path : String):
	for i in PlayerDeck.size():
		if PlayerDeck[i] == path:
			PlayerDeck.remove_at(i)
			break

func AddToDeck(path : String):
	PlayerDeck.append(path)

#func _kill_on_end(t : Tween):
	#await t.finished
	#t.kill()
