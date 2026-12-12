class_name PlayerAim
extends Node2D
## Aim component. Sits at chest height on the Player and rotates toward the
## mouse. Other components (throwing, in 1.4) read `direction`; this node
## never calls up into the Player.

## Unit vector from this node toward the mouse, in world space.
var direction: Vector2 = Vector2.RIGHT


func _process(_delta: float) -> void:
	# get_global_mouse_position() already undoes camera position and zoom,
	# so the aim stays correct wherever the camera is.
	var to_mouse := get_global_mouse_position() - global_position
	if to_mouse.is_zero_approx():
		return
	direction = to_mouse.normalized()
	global_rotation = direction.angle()
