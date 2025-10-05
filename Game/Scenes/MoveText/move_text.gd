extends RichTextLabel
class_name MoveText


var is_moving_text : bool = false
func move_text(Text : String, from : Vector2, to : Vector2, time : float):
	if is_moving_text:
		return
	is_moving_text = true
	self.text = Text
	self.modulate = Color.TRANSPARENT
	self.global_position = from
	var t : Tween = G.NewTween().set_parallel(true).set_trans(Tween.TRANS_BACK)
	t.tween_property(self, "modulate", Color.WHITE, time/5)
	t.tween_property(self, "global_position", to, time)
	await t.finished
	t = G.NewTween()
	t.tween_property(self, "modulate", Color.TRANSPARENT, time/5)
	await t.finished
	is_moving_text = false
	queue_free()
