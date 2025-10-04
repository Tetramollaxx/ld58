extends Area2D
class_name Card

@export var OriginPos : Vector2 = Vector2(-1,-1)
@export var CanBeGived : bool = true

var cardArea : CardArea
var old_rot : float

@onready var graphics: Node2D = $Container/Follower/Graphics


func _ready() -> void:
	if OriginPos != Vector2(-1,-1):
		global_position = OriginPos

# card dragging
func _input(event: InputEvent) -> void:
	
	if !G.PlayerCanInput: return
	
	if event is InputEventMouseButton:
		_check_card_drag(event)


func _check_card_drag(event : InputEventMouseButton):
	if event.pressed == true and G.main.DraggingCard == null and G.cursor.CollidingWith == self:
		G.main.DraggingCard = self
		return
	if G.main.DraggingCard == self:
		G.main.DraggingCard = null
		if OriginPos != Vector2(-1,-1):
			global_position = OriginPos
