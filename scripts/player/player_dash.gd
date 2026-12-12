class_name PlayerDash
extends Node
## Dash state: starts a fixed-length dash, tracks how much distance is left
## and enforces the cooldown. The Player moves the body (so walls are
## respected) and reports the distance it really travelled each frame.

signal dash_started(direction: Vector2)
signal dash_finished

@export var stats: PlayerStats

var is_dashing: bool = false

var _direction: Vector2 = Vector2.ZERO
var _remaining: float = 0.0

@onready var _cooldown: Timer = $Cooldown


func try_start(direction: Vector2) -> void:
	if is_dashing or not _cooldown.is_stopped():
		return
	_direction = direction
	_remaining = stats.dash_distance
	is_dashing = true
	_cooldown.start(stats.dash_cooldown)
	dash_started.emit(direction)


## Velocity for this physics frame. Slows on the last frame so the dash ends
## exactly at the fixed distance instead of overshooting.
func velocity_for(delta: float) -> Vector2:
	return _direction * minf(stats.dash_speed, _remaining / delta)


## Report how far the body actually moved. A wall stops the dash early.
func advance(travelled: float) -> void:
	_remaining -= travelled
	if _remaining <= 0.01 or travelled < 0.01:
		is_dashing = false
		dash_finished.emit()
