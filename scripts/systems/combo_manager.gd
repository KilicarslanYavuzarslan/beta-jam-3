class_name ComboManager
extends Node
## Tracks consecutive snowball hits, decay timer, and Snow Fever activation.

@export var hits_to_fill: int = 3
@export var decay_time: float = 3.2
@export var fever_duration: float = 6.0

var _streak: int = 0
var _decay_timer: float = 0.0
var _fever_active: bool = false
var _fever_timer: float = 0.0


func _ready() -> void:
	Events.target_hit.connect(_on_target_hit)
	Events.snowball_missed.connect(_on_snowball_missed)
	Events.ultimate_used.connect(_on_ultimate_used)


func _process(delta: float) -> void:
	if _fever_active:
		_fever_timer -= delta
		var ratio := clampf(_fever_timer / fever_duration, 0.0, 1.0)
		Events.combo_changed.emit(_streak, ratio)
		if _fever_timer <= 0.0:
			_end_fever()
		return

	if _streak > 0:
		_decay_timer -= delta
		if _decay_timer <= 0.0:
			_reset_combo()


func _on_target_hit(_target: Node, _damage: int, _direction: Vector2) -> void:
	_streak += 1
	_decay_timer = decay_time

	if _fever_active:
		_fever_timer = minf(_fever_timer + 1.0, fever_duration)
		Events.combo_changed.emit(_streak, _fever_timer / fever_duration)
		return

	var ratio := clampf(float(_streak) / float(hits_to_fill), 0.0, 1.0)
	Events.combo_changed.emit(_streak, ratio)

	if _streak >= hits_to_fill:
		_start_fever()


func _on_snowball_missed() -> void:
	if not _fever_active and _streak > 0:
		_reset_combo()


func _on_ultimate_used() -> void:
	if _fever_active:
		_end_fever()
	else:
		_reset_combo()


func _start_fever() -> void:
	_fever_active = true
	_fever_timer = fever_duration
	Events.snow_fever_active = true
	Events.combo_is_full = true
	Events.combo_full.emit()
	Events.snow_fever_changed.emit(true)


func _end_fever() -> void:
	_fever_active = false
	_streak = 0
	Events.snow_fever_active = false
	Events.combo_is_full = false
	Events.snow_fever_changed.emit(false)
	Events.combo_changed.emit(0, 0.0)


func _reset_combo() -> void:
	_streak = 0
	_decay_timer = 0.0
	Events.combo_is_full = false
	Events.combo_changed.emit(0, 0.0)
