extends Entity
class_name Card

@export var OriginPos : Vector2 = Vector2(-1,-1)
@export var CanBeGived : bool = true

var cardArea : CardArea
var old_rot : float

var data_path : String

@onready var graphics: Node2D = %Graphics
@onready var fg: Sprite2D = %FG
var visual_elements: Dictionary[String, Node]

signal animation_finished
var animation_finish_orride : bool = false

func _ready() -> void:
	for c in %VisualElements.get_children():
		visual_elements[c.name] = c
	super._ready()
	if OriginPos != Vector2(-1,-1):
		global_position = OriginPos

# card dragging
func _input(event: InputEvent) -> void:
	
	if event is InputEventMouseMotion:
		if G.cursor.CollidingWith == self and G.main.DraggingCard != self:
			VFXCardUp()
		else:
			VFXCardDown()
	
	if !G.PlayerCanInput: return
	
	if event is InputEventMouseButton:
		_check_card_drag(event)


func VFXCardUp():
	var t : Tween = G.NewTween().set_ease(Tween.EASE_IN)
	t.tween_property(fg, "position:y", 230, 0.2)

func VFXCardDown():
	var t : Tween = G.NewTween().set_ease(Tween.EASE_IN)
	t.tween_property(fg, "position:y", 256, 0.2)

func VFXCardJump():
	%CardJumpSfx.play()
	var t : Tween = G.NewTween().set_ease(Tween.EASE_IN)
	%JumpFX.emitting = true
	t.tween_property(graphics, "scale", Vector2.ONE * 1.3, 0.1)
	await t.finished
	t = G.NewTween().set_ease(Tween.EASE_IN)
	t.tween_property(graphics, "scale", Vector2.ONE, 0.1)

func _check_card_drag(event : InputEventMouseButton):
	if event.pressed == true and G.main.DraggingCard == null and G.cursor.CollidingWith == self:
		G.main.DraggingCard = self
		%StartDragSFX.play()
		graphics.z_index = 11
		return
	if G.main.DraggingCard == self:
		G.main.DraggingCard = null
		%CardLayOnBoardSfx.play()
		graphics.z_index = 0
		if OriginPos != Vector2(-1,-1):
			global_position = OriginPos

func DelCard(play_anim : bool = true):
	if play_anim:
		var t : Tween = G.NewTween().set_parallel(true).set_ease(Tween.EASE_IN)
		t.tween_property(%Arm, "modulate", Color.WHITE, 0.1)
		t.tween_property(%Arm, "position:y", -490.0, 0.2)
		await t.finished
		%CardDeleteSFX.play(	)
		t = G.NewTween().set_parallel(true).set_ease(Tween.EASE_IN)
		#t.tween_property(%FG, "modulate", Color.TRANSPARENT, 0.2)
		t.tween_property(self, "global_position:y", %Arm.global_position.y-1000, 0.1)
		t.tween_property(%Arm, "position:y", -1000, 0.1)
		await t.finished
	queue_free()
