class_name PlayerHealth
extends Node
## The player's health: takes damage from the player's Hurtbox, grants
## invulnerability after a hit and during a dash, and announces health and
## death through Events. While invulnerable the hurtbox stops being
## monitorable, so enemy snowballs fly straight through the player.

@export var stats: PlayerHealthStats
@export var hurtbox: Hurtbox
@export var dash: PlayerDash
## The visible body, blinked while invulnerable after a hit.
@export var body: CanvasItem

var _dash_active: bool = false
var _blink_tween: Tween

@onready var _health: Health = $Health
@onready var _invulnerable_timer: Timer = $InvulnerableTimer
@onready var _regen_timer: Timer = $RegenTimer


func _ready() -> void:
	_health.max_health = stats.max_health
	_health.restore()
	hurtbox.hit_taken.connect(_on_hurtbox_hit_taken)
	dash.dash_started.connect(_on_dash_dash_started)
	dash.dash_finished.connect(_on_dash_dash_finished)
	# Deferred: the HUD is built after the player and must be listening first.
	_announce_health.call_deferred()


func _announce_health() -> void:
	Events.player_health_changed.emit(_health.current, _health.max_health)


## Hit-invulnerability or a dash makes the hurtbox ignorable.
func _refresh_hurtbox() -> void:
	var invulnerable := _dash_active or not _invulnerable_timer.is_stopped()
	hurtbox.set_deferred("monitorable", not invulnerable)


func _start_blink() -> void:
	_stop_blink()
	_blink_tween = create_tween().set_loops()
	_blink_tween.tween_property(body, "modulate:a", stats.blink_alpha, stats.blink_interval)
	_blink_tween.tween_property(body, "modulate:a", 1.0, stats.blink_interval)


func _stop_blink() -> void:
	if _blink_tween:
		_blink_tween.kill()
	body.modulate.a = 1.0


func _on_hurtbox_hit_taken(damage: int, _direction: Vector2) -> void:
	_health.take_damage(damage)
	Events.player_health_changed.emit(_health.current, _health.max_health)
	_regen_timer.stop()
	if _health.current == 0:
		_stop_blink()
		hurtbox.set_deferred("monitorable", false)
		Events.player_died.emit()
		return
	_invulnerable_timer.start(stats.hit_invulnerable_duration)
	_start_blink()
	_start_regen(stats.regen_delay)
	_refresh_hurtbox()


func _on_invulnerable_timer_timeout() -> void:
	_stop_blink()
	_refresh_hurtbox()


func _on_dash_dash_started(_direction: Vector2) -> void:
	if not stats.dash_grants_iframes:
		return
	_dash_active = true
	_refresh_hurtbox()


func _on_dash_dash_finished() -> void:
	if not _dash_active:
		return
	_dash_active = false
	# A short grace period after the dash; never cuts a longer hit-invulnerability short.
	if _invulnerable_timer.time_left < stats.dash_iframes_after:
		_invulnerable_timer.start(stats.dash_iframes_after)
	_refresh_hurtbox()


## Health comes back one point at a time after a quiet moment; a new hit
## restarts the wait (see _on_hurtbox_hit_taken).
func _start_regen(wait: float) -> void:
	if stats.regen_delay > 0.0:
		_regen_timer.start(wait)


func _on_regen_timer_timeout() -> void:
	_health.heal(1)
	Events.player_health_changed.emit(_health.current, _health.max_health)
	if _health.current < _health.max_health:
		_start_regen(stats.regen_interval)
