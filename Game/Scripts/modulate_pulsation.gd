@tool
extends CanvasItem

@export var enabled : bool = true
@export var From : Color
@export var To : Color
@export var Freq : float = 1

var timer : float = 0

func _process(delta: float) -> void:
	if !enabled:
		return
	timer += delta
	
	modulate = From.lerp(To, (sin(timer * Freq) + 1) / 2)
