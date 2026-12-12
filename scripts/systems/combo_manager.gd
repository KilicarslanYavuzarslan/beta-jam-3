class_name ComboManager
extends Node
## Owns the combo state: the bar (fills per hit, drains when idle) and the
## hit streak that starts Snow Fever. Everything is driven by Timers and a
## Tween, so nothing runs per frame. Other systems only see the Events signals.

@export var stats: ComboStats

var _bar: float = 0.0
var _streak: int = 0
var _fever_active: bool = false
var _drain_tween: Tween

@onready var _streak_timer: Timer = $StreakTimer
@onready var _bar_delay_timer: Timer = $BarDelayTimer
@onready var _fever_timer: Timer = $FeverTimer


func _ready() -> void:
	Events.target_hit.connect(_on_events_target_hit)
	Events.snowball_missed.connect(_on_events_snowball_missed)
	Events.ultimate_used.connect(_on_events_ultimate_used)


func _on_events_target_hit(_target: Node, _damage: int, _direction: Vector2) -> void:
	_streak += 1
	Events.streak_changed.emit(_streak)
	_streak_timer.start(stats.streak_timeout)
	_fill_bar()
	if _fever_active:
		# Keep the fever alive while the player keeps hitting.
		_fever_timer.start(minf(_fever_timer.time_left + stats.fever_hit_bonus, stats.fever_duration))
	elif _streak >= stats.fever_streak:
		_start_fever()


func _on_events_snowball_missed() -> void:
	# A running fever is a reward: misses do not break it.
	if not _fever_active:
		_reset_streak()


func _on_events_ultimate_used() -> void:
	_stop_drain()
	_bar_delay_timer.stop()
	_set_bar(0.0)


func _on_streak_timer_timeout() -> void:
	if not _fever_active:
		_reset_streak()


func _on_bar_delay_timer_timeout() -> void:
	# Drain time scales with how much is left, so the drain speed is constant.
	_drain_tween = create_tween()
	_drain_tween.tween_method(_set_bar, _bar, 0.0, stats.bar_decay_time * _bar)


func _on_fever_timer_timeout() -> void:
	_fever_active = false
	Events.snow_fever_changed.emit(false)
	Events.music_speed_changed.emit(1.0)
	_reset_streak()


func _fill_bar() -> void:
	var was_full := _bar >= 1.0
	_stop_drain()
	_set_bar(minf(_bar + stats.bar_per_hit, 1.0))
	_bar_delay_timer.start(stats.bar_decay_delay)
	if _bar >= 1.0 and not was_full:
		Events.combo_full.emit()


func _set_bar(value: float) -> void:
	_bar = value
	Events.combo_bar_changed.emit(_bar)


func _stop_drain() -> void:
	if _drain_tween:
		_drain_tween.kill()


func _reset_streak() -> void:
	if _streak == 0:
		return
	_streak = 0
	_streak_timer.stop()
	Events.streak_changed.emit(0)


func _start_fever() -> void:
	_fever_active = true
	_fever_timer.start(stats.fever_duration)
	Events.snow_fever_changed.emit(true)
	Events.music_speed_changed.emit(stats.fever_music_speed)
