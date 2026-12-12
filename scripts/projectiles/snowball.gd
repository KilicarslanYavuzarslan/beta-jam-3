class_name Snowball
extends Area2D

@onready var _ball: Node2D = $Ball

var _direction: Vector2
var _speed: float
var _flight_distance: float = 1.0
var _arc_peak_height: float
var _damage: int
var _spent: bool = false
var _travelled: float = 0.0


func launch(start: Vector2, direction: Vector2, flight_distance: float, stats: SnowballStats) -> void:
	global_position = start
	scale = Vector2.ONE * stats.size_scale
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

	var progress := _travelled / _flight_distance
	_ball.position.y = -4.0 * _arc_peak_height * progress * (1.0 - progress)

	if _travelled >= _flight_distance:
		if not _spent:
			_spent = true
			Events.snowball_missed.emit()
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	if _spent:
		return
	_spent = true
	(area as Hurtbox).take_hit(_damage, _direction)
	queue_free()


func _on_body_entered(_body: Node2D) -> void:
	if _spent:
		return
	_spent = true
	Events.snowball_missed.emit()
	queue_free()
