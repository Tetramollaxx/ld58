extends Area2D
class_name Cursor 


var CollidingWith : Area2D


func _ready():
	G.cursor = self

func _process(_delta : float):
	global_position = get_global_mouse_position()
	
	if get_overlapping_areas():
		CollidingWith = get_overlapping_areas()[0]
	else:
		CollidingWith = null
