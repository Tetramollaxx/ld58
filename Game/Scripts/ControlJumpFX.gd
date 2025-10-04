extends Control
class_name ControlJumpFX


var gPos : Vector2

var is_animating : bool

func _ready():
	scale = Vector2.ONE

func VFXJump(amount : float = 1.1, time : float = 0.2):
	if not is_node_ready():
		return
	if is_animating:
		return
	
	is_animating = true
	var t : Tween = G.NewTween().set_parallel(true)
	
	gPos = global_position
	
	var new_scale : Vector2 = amount * Vector2.ONE
	var delta_scale = new_scale - scale
	var delta_size = size * delta_scale
	var new_pos = global_position - (delta_size / 2)

	t.tween_property(self, "global_position", new_pos, time)
	t.tween_property(self, "scale", new_scale, time)
	await t.finished
	t = G.NewTween().set_parallel(true)
	t.tween_property(self, "global_position", gPos, time/2)
	t.tween_property(self, "scale", Vector2.ONE, time/2)
	await t.finished
	is_animating = false
