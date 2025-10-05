extends Control
class_name Tooltip


func ShowTooltip(Name : String, description : String, age : int, worth : int, job : String):
	
	%Name.text = Name
	%Description.text = description
	
	%Stats.text = "[color=teal] Age: " + str(age) + "[color=steel_blue]  Job: " + job + "[color=peru]  Worth: " + str(worth)
	
	show()
	
	_vfx_jump()

func HideTooltip():
	hide()


var _is_vfx_playing : bool = false
func _vfx_jump():
	if _is_vfx_playing:
		return
	_is_vfx_playing = true
	var t : Tween = G.NewTween()
	t.tween_property(self, "scale", 1.1 * Vector2.ONE, 0.1)
	await t.finished
	t = G.NewTween()
	t.tween_property(self, "scale", Vector2.ONE, 0.1)
	await t.finished
	_is_vfx_playing = false
