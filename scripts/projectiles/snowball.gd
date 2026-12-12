class_name Snowball
extends Area2D
## A thrown snowball. Its position is the point on the ground (where the
## shadow is); the visible ball is lifted above it to fake an arc. It flies
## straight to the landing point, then disappears.

## Emitted once when the flight ends at its landing point (not when it hits
## something on the way). The ultimate uses this to trigger its blast.
signal landed(at: Vector2)

## Landing or hitting a wall counts as a miss and breaks the combo streak.
## The ultimate's ball turns this off.
@export var reports_miss: bool = true

@onready var _ball: Node2D = $Ball

var _direction: Vector2
var _speed: float
var _flight_distance: float = 1.0
var _arc_peak_height: float
var _damage: int
# Set on the first hit so one snowball can never hit two things.
var _spent: bool = false
var _travelled: float = 0.0


## Card buff: call right after launch().
func boost_speed(multiplier: float) -> void:
	_speed *= multiplier


## Call once, right after adding the snowball to the scene tree.
func launch(start: Vector2, direction: Vector2, flight_distance: float, stats: SnowballStats) -> void:
	global_position = start
	scale = Vector2.ONE * stats.size_scale
	# Physics interpolation would otherwise smear the ball from its old
	# position (the origin) to `start` on its first frame.
	reset_physics_interpolation()
	_direction = direction
	_speed = stats.speed
	_flight_distance = flight_distance
	_arc_peak_height = stats.arc_peak_height
	_damage = stats.damage


func _physics_process(delta: float) -> void:
	var step := minf(_speed * delta, _flight_distance - _travelled)
	position += _direction * step
	_travelled += step

	# Parabola: 0 at launch, peak at the middle, 0 again on landing.
	var progress := _travelled / _flight_distance
	_ball.position.y = -4.0 * _arc_peak_height * progress * (1.0 - progress)

	if _travelled >= _flight_distance:
		_land()


## The end of the flight. Physics only reports overlaps after a step, so the
## ball waits two physics frames: a ball that lands right on a target still
## counts as a hit instead of being freed before the hit is reported.
func _land() -> void:
	set_physics_process(false)
	await get_tree().physics_frame
	await get_tree().physics_frame
	if not _spent:
		_spent = true
		_make_noise()
		_report_miss()
		landed.emit(global_position)
	queue_free()


## Only hurtboxes of targets are on this snowball's collision mask, so it
## can never hit the player who threw it.
func _on_area_entered(area: Area2D) -> void:
	if _spent:
		return
	_spent = true
	_make_noise()
	(area as Hurtbox).take_hit(_damage, _direction)
	queue_free()


## Walls stop the ball one step later (deferred). When a wall and a target are
## touched in the same physics step, the order of the two signals is not
## defined; this way the hit on the target always wins.
func _on_body_entered(_body: Node2D) -> void:
	_stop_at_wall.call_deferred()


func _stop_at_wall() -> void:
	if _spent:
		return
	_spent = true
	_make_noise()
	_report_miss()
	queue_free()


## The thud of the snowball: nearby civilians hear it and run away.
func _make_noise() -> void:
	Events.snowball_noise.emit(global_position)


func _report_miss() -> void:
	if reports_miss:
		Events.snowball_missed.emit()
