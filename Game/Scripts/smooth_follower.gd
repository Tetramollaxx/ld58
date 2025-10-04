@tool
extends Node2D


@export var MoveOnReady: bool = true
@export var Acceleration : float = 1000
@export var Angle : float = 90
@export var RotationScale : float = 0.45
@export var TargetNode : Node2D


func _check() -> bool:
	if Engine.is_editor_hint():
		return true
	else:
		push_error("No target node for smooth follower !!! ")
		return false


func _ready() -> void:
	if !MoveOnReady:
		return
	
	if !TargetNode:
		if _check(): return
		
	global_position = TargetNode.global_position


func _process(delta: float) -> void:
	if !TargetNode:
		if _check(): return
	var TargetPos = TargetNode.global_position
	
	rotation_degrees = clamp(global_position.distance_to(TargetPos)
							 * RotationScale
							 * global_position.direction_to(TargetPos).x,
							 -Angle, Angle)
	
	if global_position.distance_to(TargetPos) > 0.1:
		global_position = global_position.move_toward(TargetPos, delta * Acceleration)
