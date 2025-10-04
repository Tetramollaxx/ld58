extends Node
class_name Global

#game state
var TimeScale : float = 1.0

#locator
var main : Main
var cursor : Cursor

#player
var PlayerCanInput : bool = true

var ShowTutorial : bool = false

var RoundCount : int = 0

var PlayerDeck : Array[String] = [
	"res://Game/Cards/RegularMan.tres",
	"res://Game/Cards/RegularMan.tres",
	"res://Game/Cards/RegularMan.tres",
	"res://Game/Cards/RegularMan.tres",
]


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
